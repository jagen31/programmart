#lang racket/base

;; Live MIDI out over CoreMIDI: send [status d1 d2] messages to a destination
;; (by default the IAC bus GrandOrgue listens on) the moment they're asked for,
;; with no ChucK process or file in between.  Used by the keyboard player, where
;; every key-down / key-up has to land immediately.

(require ffi/unsafe ffi/unsafe/define)
(provide midi-out-open midi-out-send! midi-out-name midi-destination-names)

;; both #f on a system other than Mac OS, where there are no destinations
(define coremidi
  (ffi-lib "/System/Library/Frameworks/CoreMIDI.framework/CoreMIDI" #:fail (lambda () #f)))
(define corefoundation
  (ffi-lib "/System/Library/Frameworks/CoreFoundation.framework/CoreFoundation" #:fail (lambda () #f)))
(define available? (and coremidi corefoundation #t))
(define-ffi-definer defmidi coremidi #:default-make-fail make-not-available)
(define-ffi-definer defcf corefoundation #:default-make-fail make-not-available)

(define _CFStringRef (_cpointer/null 'CFString))
(define _MIDIObjectRef _uint32)
(define _OSStatus _sint32)
(define kCFStringEncodingUTF8 #x08000100)

(defcf CFStringGetCString (_fun _CFStringRef _bytes _long _uint32 -> _bool))
(defcf CFStringCreateWithCString (_fun _pointer _string _uint32 -> _CFStringRef))

(defmidi MIDIGetNumberOfDestinations (_fun -> _ulong))
(defmidi MIDIGetDestination (_fun _ulong -> _MIDIObjectRef))
(defmidi MIDIObjectGetStringProperty
  (_fun _MIDIObjectRef _CFStringRef (out : (_ptr o _CFStringRef)) -> (r : _OSStatus) -> (values r out)))
(defmidi MIDIClientCreate
  (_fun _CFStringRef _pointer _pointer (out : (_ptr o _MIDIObjectRef)) -> (r : _OSStatus) -> (values r out)))
(defmidi MIDIOutputPortCreate
  (_fun _MIDIObjectRef _CFStringRef (out : (_ptr o _MIDIObjectRef)) -> (r : _OSStatus) -> (values r out)))
(defmidi MIDIPacketListInit (_fun _pointer -> _pointer))
(defmidi MIDIPacketListAdd (_fun _pointer _ulong _pointer _uint64 _ulong _bytes -> _pointer))
(defmidi MIDISend (_fun _MIDIObjectRef _MIDIObjectRef _pointer -> _OSStatus))

;; property keys are matched by string value (the exported constants read back
;; null through the dyld shared cache)
(define prop-display-name
  (and available? (CFStringCreateWithCString #f "displayName" kCFStringEncodingUTF8)))

(define (destination-count) (if available? (MIDIGetNumberOfDestinations) 0))

(define (endpoint-name ref)
  (define-values (r s) (MIDIObjectGetStringProperty ref prop-display-name))
  (and (zero? r) s
       (let ([buf (make-bytes 256 0)])
         (and (CFStringGetCString s buf 256 kCFStringEncodingUTF8)
              (let ([z (for/or ([i (in-range 256)]) (and (zero? (bytes-ref buf i)) i))])
                (bytes->string/utf-8 (subbytes buf 0 (or z 0)) #\?))))))

(define (midi-destination-names)
  (for/list ([i (in-range (destination-count))])
    (or (endpoint-name (MIDIGetDestination i)) "?")))

;; a destination whose name contains `want`; else an IAC bus; else the only one
(define (find-destination want)
  (define n (destination-count))
  (define (match-name rx)
    (for/or ([i (in-range n)])
      (define ref (MIDIGetDestination i))
      (define nm (endpoint-name ref))
      (and nm (regexp-match? rx nm) (cons ref nm))))
  (or (and want (match-name (regexp (regexp-quote want))))
      (match-name #rx"IAC")
      (and (= n 1) (cons (MIDIGetDestination 0) (endpoint-name (MIDIGetDestination 0))))))

;; an open output: client port + destination + a reusable packet-list buffer
(struct midi-out (port dest name buf))

(define the-client #f)
(define (client!)
  (or the-client
      (let-values ([(r c) (MIDIClientCreate
                           (CFStringCreateWithCString #f "programmart keyboard" kCFStringEncodingUTF8)
                           #f #f)])
        (unless (zero? r) (error 'midi-out-open "MIDIClientCreate failed (~a)" r))
        (set! the-client c)
        c)))

;; open an output to the destination named like `want` (#f = the IAC bus).
;; Returns #f if there is no such destination.
(define (midi-out-open [want #f])
  (define d (find-destination want))
  (and d
       (let-values ([(r port) (MIDIOutputPortCreate
                               (client!)
                               (CFStringCreateWithCString #f "keys out" kCFStringEncodingUTF8))])
         (unless (zero? r) (error 'midi-out-open "MIDIOutputPortCreate failed (~a)" r))
         (midi-out port (car d) (cdr d) (malloc 4096 'raw)))))

;; send a list of (status d1 d2) messages, now, in order
(define BUF 4096)
(define (midi-out-send! o msgs)
  (when (pair? msgs)
    (define buf (midi-out-buf o))
    (let loop ([msgs msgs])
      (unless (null? msgs)
        ;; a packet list holds plenty, but chunk to stay well inside the buffer
        (define-values (now later)
          (if (> (length msgs) 200) (values (take* msgs 200) (list-tail msgs 200)) (values msgs '())))
        (define pkt
          (for/fold ([pkt (MIDIPacketListInit buf)]) ([m (in-list now)])
            (define b (apply bytes (map (lambda (x) (bitwise-and x 255)) m)))
            (or (and pkt (MIDIPacketListAdd buf BUF pkt 0 (bytes-length b) b)) pkt)))
        (void pkt)
        (MIDISend (midi-out-port o) (midi-out-dest o) buf)
        (loop later)))))

(define (take* l n) (if (or (zero? n) (null? l)) '() (cons (car l) (take* (cdr l) (sub1 n)))))
