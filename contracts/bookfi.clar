;; BookFi - Blockchain eBook Publishing Platform
;; A decentralized system for immutable eBook ownership and publishing

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-price (err u104))
(define-constant err-insufficient-funds (err u105))
(define-constant err-book-unavailable (err u106))
(define-constant err-invalid-params (err u107))
(define-constant err-already-purchased (err u108))
(define-constant err-transfer-failed (err u109))
(define-constant err-not-author (err u110))

;; Data Variables
(define-data-var next-author-id uint u1)
(define-data-var next-book-id uint u1)
(define-data-var platform-fee-percentage uint u5) ;; 5% platform fee
(define-data-var total-books-published uint u0)
(define-data-var total-sales-volume uint u0)

;; Author Profile Structure
(define-map authors
  { author-id: uint }
  {
    wallet: principal,
    name: (string-ascii 100),
    bio: (string-utf8 500),
    registered-at: uint,
    total-books: uint,
    total-earnings: uint,
    is-verified: bool
  }
)

;; Wallet to Author ID mapping
(define-map wallet-to-author
  { wallet: principal }
  { author-id: uint }
)

;; Book Metadata Structure
(define-map books
  { book-id: uint }
  {
    author-id: uint,
    title: (string-utf8 200),
    description: (string-utf8 1000),
    isbn: (string-ascii 20),
    price: uint,
    published-at: uint,
    last-updated: uint,
    total-copies-sold: uint,
    revenue-generated: uint,
    is-available: bool,
    edition: uint,
    category: (string-ascii 50)
  }
)

;; Book Ownership/Purchase Records
(define-map book-ownership
  { book-id: uint, reader: principal }
  {
    purchased-at: uint,
    price-paid: uint,
    access-granted: bool
  }
)

;; Reader's Library
(define-map reader-library
  { reader: principal, book-id: uint }
  { owns: bool }
)

;; Sales Analytics per Book
(define-map book-sales-stats
  { book-id: uint }
  {
    total-revenue: uint,
    total-purchases: uint,
    last-sale-at: uint
  }
)

;; Author Earnings Tracker
(define-map author-earnings
  { author-id: uint }
  {
    total-earned: uint,
    total-withdrawn: uint,
    pending-balance: uint
  }
)

;; Read-only functions

;; Get author profile by ID
(define-read-only (get-author (author-id uint))
  (map-get? authors { author-id: author-id })
)

;; Get author ID by wallet
(define-read-only (get-author-by-wallet (wallet principal))
  (map-get? wallet-to-author { wallet: wallet })
)

;; Get book details
(define-read-only (get-book (book-id uint))
  (map-get? books { book-id: book-id })
)

;; Check if reader owns a book
(define-read-only (has-book-access (book-id uint) (reader principal))
  (default-to false
    (get access-granted
      (map-get? book-ownership { book-id: book-id, reader: reader })
    )
  )
)

;; Get book purchase details
(define-read-only (get-purchase-record (book-id uint) (reader principal))
  (map-get? book-ownership { book-id: book-id, reader: reader })
)

;; Get book sales statistics
(define-read-only (get-book-stats (book-id uint))
  (map-get? book-sales-stats { book-id: book-id })
)

;; Get author earnings
(define-read-only (get-author-earnings (author-id uint))
  (map-get? author-earnings { author-id: author-id })
)

;; Get platform statistics
(define-read-only (get-platform-stats)
  {
    total-books: (var-get total-books-published),
    total-sales: (var-get total-sales-volume),
    total-authors: (- (var-get next-author-id) u1),
    platform-fee: (var-get platform-fee-percentage)
  }
)

;; Get next available IDs
(define-read-only (get-next-author-id)
  (var-get next-author-id)
)

(define-read-only (get-next-book-id)
  (var-get next-book-id)
)

;; Public functions

;; Register as an author
(define-public (register-author (name (string-ascii 100)) (bio (string-utf8 500)))
  (let
    (
      (author-id (var-get next-author-id))
      (caller tx-sender)
    )
    ;; Check if already registered
    (asserts! (is-none (map-get? wallet-to-author { wallet: caller })) err-already-exists)
    ;; Validate inputs
    (asserts! (> (len name) u0) err-invalid-params)
    
    ;; Store author profile
    (map-set authors
      { author-id: author-id }
      {
        wallet: caller,
        name: name,
        bio: bio,
        registered-at: stacks-block-height,
        total-books: u0,
        total-earnings: u0,
        is-verified: false
      }
    )
    
    ;; Map wallet to author ID
    (map-set wallet-to-author
      { wallet: caller }
      { author-id: author-id }
    )
    
    ;; Initialize earnings tracker
    (map-set author-earnings
      { author-id: author-id }
      {
        total-earned: u0,
        total-withdrawn: u0,
        pending-balance: u0
      }
    )
    
    ;; Increment author ID counter
    (var-set next-author-id (+ author-id u1))
    
    (ok author-id)
  )
)

;; Publish a new book
(define-public (publish-book 
    (title (string-utf8 200))
    (description (string-utf8 1000))
    (isbn (string-ascii 20))
    (price uint)
    (category (string-ascii 50))
  )
  (let
    (
      (author-lookup (map-get? wallet-to-author { wallet: tx-sender }))
      (book-id (var-get next-book-id))
    )
    ;; Verify caller is registered author
    (asserts! (is-some author-lookup) err-unauthorized)
    
    (let
      (
        (author-id (get author-id (unwrap-panic author-lookup)))
        (author-data (unwrap-panic (map-get? authors { author-id: author-id })))
      )
      ;; Validate inputs
      (asserts! (> (len title) u0) err-invalid-params)
      (asserts! (> price u0) err-invalid-price)
      
      ;; Store book metadata
      (map-set books
        { book-id: book-id }
        {
          author-id: author-id,
          title: title,
          description: description,
          isbn: isbn,
          price: price,
          published-at: stacks-block-height,
          last-updated: stacks-block-height,
          total-copies-sold: u0,
          revenue-generated: u0,
          is-available: true,
          edition: u1,
          category: category
        }
      )
      
      ;; Initialize sales stats
      (map-set book-sales-stats
        { book-id: book-id }
        {
          total-revenue: u0,
          total-purchases: u0,
          last-sale-at: u0
        }
      )
      
      ;; Update author's book count
      (map-set authors
        { author-id: author-id }
        (merge author-data { total-books: (+ (get total-books author-data) u1) })
      )
      
      ;; Update platform statistics
      (var-set next-book-id (+ book-id u1))
      (var-set total-books-published (+ (var-get total-books-published) u1))
      
      (ok book-id)
    )
  )
)

;; Purchase a book
(define-public (purchase-book (book-id uint))
  (let
    (
      (book-data (unwrap! (map-get? books { book-id: book-id }) err-not-found))
      (buyer tx-sender)
      (book-price (get price book-data))
      (author-id (get author-id book-data))
    )
    ;; Validate book availability
    (asserts! (get is-available book-data) err-book-unavailable)
    
    ;; Check if already purchased
    (asserts! (is-none (map-get? book-ownership { book-id: book-id, reader: buyer })) err-already-purchased)
    
    ;; Get author details
    (let
      (
        (author-data (unwrap! (map-get? authors { author-id: author-id }) err-not-found))
        (author-wallet (get wallet author-data))
        (platform-fee (/ (* book-price (var-get platform-fee-percentage)) u100))
        (author-payment (- book-price platform-fee))
      )
      ;; Transfer payment to author
      (try! (stx-transfer? author-payment buyer author-wallet))
      
      ;; Transfer platform fee to contract owner
      (try! (stx-transfer? platform-fee buyer contract-owner))
      
      ;; Grant book access to buyer
      (map-set book-ownership
        { book-id: book-id, reader: buyer }
        {
          purchased-at: stacks-block-height,
          price-paid: book-price,
          access-granted: true
        }
      )
      
      ;; Add to reader's library
      (map-set reader-library
        { reader: buyer, book-id: book-id }
        { owns: true }
      )
      
      ;; Update book statistics
      (map-set books
        { book-id: book-id }
        (merge book-data {
          total-copies-sold: (+ (get total-copies-sold book-data) u1),
          revenue-generated: (+ (get revenue-generated book-data) book-price)
        })
      )
      
      ;; Update sales stats
      (let
        (
          (current-stats (default-to 
            { total-revenue: u0, total-purchases: u0, last-sale-at: u0 }
            (map-get? book-sales-stats { book-id: book-id })
          ))
        )
        (map-set book-sales-stats
          { book-id: book-id }
          {
            total-revenue: (+ (get total-revenue current-stats) book-price),
            total-purchases: (+ (get total-purchases current-stats) u1),
            last-sale-at: stacks-block-height
          }
        )
      )
      
      ;; Update author earnings
      (let
        (
          (current-earnings (default-to
            { total-earned: u0, total-withdrawn: u0, pending-balance: u0 }
            (map-get? author-earnings { author-id: author-id })
          ))
        )
        (map-set author-earnings
          { author-id: author-id }
          {
            total-earned: (+ (get total-earned current-earnings) author-payment),
            total-withdrawn: (get total-withdrawn current-earnings),
            pending-balance: (+ (get pending-balance current-earnings) author-payment)
          }
        )
      )
      
      ;; Update author profile
      (map-set authors
        { author-id: author-id }
        (merge author-data {
          total-earnings: (+ (get total-earnings author-data) author-payment)
        })
      )
      
      ;; Update platform statistics
      (var-set total-sales-volume (+ (var-get total-sales-volume) book-price))
      
      (ok true)
    )
  )
)

;; Update book availability
(define-public (toggle-book-availability (book-id uint))
  (let
    (
      (book-data (unwrap! (map-get? books { book-id: book-id }) err-not-found))
      (author-lookup (unwrap! (map-get? wallet-to-author { wallet: tx-sender }) err-unauthorized))
      (author-id (get author-id author-lookup))
    )
    ;; Verify caller is the book's author
    (asserts! (is-eq (get author-id book-data) author-id) err-not-author)
    
    ;; Toggle availability
    (map-set books
      { book-id: book-id }
      (merge book-data {
        is-available: (not (get is-available book-data)),
        last-updated: stacks-block-height
      })
    )
    
    (ok true)
  )
)

;; Update book price
(define-public (update-book-price (book-id uint) (new-price uint))
  (let
    (
      (book-data (unwrap! (map-get? books { book-id: book-id }) err-not-found))
      (author-lookup (unwrap! (map-get? wallet-to-author { wallet: tx-sender }) err-unauthorized))
      (author-id (get author-id author-lookup))
    )
    ;; Verify caller is the book's author
    (asserts! (is-eq (get author-id book-data) author-id) err-not-author)
    ;; Validate new price
    (asserts! (> new-price u0) err-invalid-price)
    
    ;; Update price
    (map-set books
      { book-id: book-id }
      (merge book-data {
        price: new-price,
        last-updated: stacks-block-height
      })
    )
    
    (ok true)
  )
)

;; Update author profile
(define-public (update-author-profile (name (string-ascii 100)) (bio (string-utf8 500)))
  (let
    (
      (author-lookup (unwrap! (map-get? wallet-to-author { wallet: tx-sender }) err-unauthorized))
      (author-id (get author-id author-lookup))
      (author-data (unwrap! (map-get? authors { author-id: author-id }) err-not-found))
    )
    ;; Validate inputs
    (asserts! (> (len name) u0) err-invalid-params)
    
    ;; Update profile
    (map-set authors
      { author-id: author-id }
      (merge author-data {
        name: name,
        bio: bio
      })
    )
    
    (ok true)
  )
)

;; Admin function to verify authors
(define-public (verify-author (author-id uint))
  (let
    (
      (author-data (unwrap! (map-get? authors { author-id: author-id }) err-not-found))
    )
    ;; Only contract owner can verify
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    ;; Set verified status
    (map-set authors
      { author-id: author-id }
      (merge author-data { is-verified: true })
    )
    
    (ok true)
  )
)

;; Admin function to update platform fee
(define-public (set-platform-fee (new-fee uint))
  (begin
    ;; Only contract owner can update
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    ;; Validate fee (max 20%)
    (asserts! (<= new-fee u20) err-invalid-params)
    
    (var-set platform-fee-percentage new-fee)
    (ok true)
  )
)

;; title: bookfi
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

