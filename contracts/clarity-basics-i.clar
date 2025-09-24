(define-read-only (show-true-i)
    true
)

(define-read-only (show-false-i)
    false
)

(define-read-only (show-true-ii)
    (not false)
)

(define-read-only (show-false-ii)
    (not true)
)

(define-read-only (add)
    (+ u1 u2)
)

(define-read-only (subtract)
    (- u1 u2)
)

(define-read-only (multiply)
    (* u2 u4)
)

(define-read-only (divide)
    (/ 8 4)
)

(define-read-only (exponent)
    (pow 2 4)
)

(define-read-only (square-root)
    (sqrti u16)
)

(define-read-only (modulo)
    (mod 7 2)
)

;; In Clarity, you must specify the maximum length for string types. For example, (string-ascii 32)
(define-data-var first-name (string-utf8 32) u"Kator")

(define-constant error (err u1))

(define-read-only (get-first-name)
    (var-get first-name)
)

(define-read-only (sum
        (a uint)
        (b uint)
    )
    (ok (+ a b))
)

;; Public Functions can be called by anyone - any user or another contract on the Stacks network. These require sending a transaction and paying transaction fees to execute.

;; In Clarity, public functions do not automatically emit events. However, you can explicitly emit events using the print function inside your public function. The print function writes a value to the transaction event log, which can be observed by off-chain indexers and listeners

(define-public (multiplication
        (x int)
        (y int)
    )
    (begin
        (print (* x y))
        (ok (* x y))
    )
)

(define-read-only (print-fullname
        (firstname (string-ascii 32))
        (lastname (string-ascii 32))
    )
    (begin
        (print (concat firstname (concat " " lastname)))
        (ok true)
    )
)

(define-data-var my-tuple {
    fullname: (string-utf8 32),
    age: uint,
    height: uint,
} {
    fullname: u"Kator Agashua",
    age: u29,
    height: u179,
})

(define-read-only (get-tuple-data)
    (begin
        (var-get my-tuple)
        (get fullname (var-get my-tuple))
    )
)

(define-public (print-both
        (first (string-ascii 40))
        (second (string-ascii 40))
    )
    (begin
        (print first)
        (print second)
        (ok true)
    )
)

(define-constant contract-owner tx-sender)

(define-constant err-invalid-caller (err u1))

(define-map recipients
    principal
    uint
)

;; Private Functions are functions that can only be called by the contract itself. It is used commonly to create "helper functions" that the contract uses but aren't meant for use by external actors.
;; They cannot be called externally. Trying to call them (even in the console) will fail.
(define-private (is-valid-caller)
    (is-eq contract-owner tx-sender)
)

(define-public (add-recipient
        (recipient principal)
        (amount uint)
    )
    (if (is-valid-caller)
        (ok (map-set recipients recipient amount))
        err-invalid-caller
    )
)

(define-public (delete-recipient (recipient principal))
    (if (is-valid-caller)
        (ok (map-delete recipients recipient))
        err-invalid-caller
    )
)

(define-read-only (get-tx-sender)
    (ok tx-sender)
)

(define-read-only (get-key-words)
    (print tx-sender)
)

;; (define-trait simple-math (
;;     (add
;;         (int int)
;;         (response int uint)
;;     )
;;     (subtract
;;         (int int)
;;         (response int uint)
;;     )
;;     (multiply
;;         (int int)
;;         (response int uint)
;;     )
;;     (divide
;;         (int int)
;;         (response int uint)
;;     )
;; ))

(define-public (sum-three
        (x uint)
        (y uint)
        (z uint)
    )
    (begin
        (let ((sum-all-three (+ x (+ y z))))
            (ok sum-all-three)
        )
    )
)

(define-data-var even-values uint u0)

(define-public (count-even (number uint))
    (begin
        (print (var-get even-values))
        ;; increment the "event-values" variable by one.
        (var-set even-values (+ (var-get even-values) u1))
        (print (var-get even-values))
        ;; check if the input number is even (number mod 2 equals 0).
        (if (is-eq (mod number u2) u0)
            (ok "the number is even")
            (err "the number is uneven")
        )
    )
)

;; Call count-even two times.
(print (count-even u4))
(print (count-even u7))

;; Will this return u1 or u2?
(print (var-get even-values))

(define-constant my-constant "This is a constant value")

(define-constant my-second-constant (concat my-constant ". It depends on the second constant."))

(define-read-only (print-constant)
    (print my-constant)
)

(define-public (test-assert (input bool))
    (begin
        (asserts! input (err "New error"))
        (ok "Completes successfully")
    )
)

(define-constant my-caller tx-sender)

(define-constant my-error (err "This is an Error"))

(define-private (is-caller-sender)
    (is-eq my-caller tx-sender)
)

(define-public (handle-assert)
    (begin
        (asserts! (is-caller-sender) my-error)
        (ok "The function passes the checks")
    )
)

(define-map names-map
    { name: (string-ascii 12) }
    { id: uint }
)

(map-set names-map { name: "blockstack" } { id: u1337 })

;; We can use a private function here because the function below does no write operation
(define-private (get-name-or-err (input (string-ascii 12)))
    (let ((raw-name (unwrap! (map-get? names-map { name: input }) (err u1))))
        (ok raw-name)
    )
)

(get-name-or-err "blockstack") ;; Returns (ok (tuple (id 1337)))
(get-name-or-err "non-existant") ;; Returns (err 1)
