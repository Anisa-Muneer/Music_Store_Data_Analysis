--1: SENIOR MOST EMPLOYEE BASED ON JOB TITLE
SELECT * FROM employee
ORDER BY levels DESC
LIMIT 1


--2:WHICH COUNTRY HAVE THE MOST INVOICE
SELECT COUNT(*) AS c,billing_country
FROM invoice
GROUP BY billing_country
ORDER BY c DESC
LIMIT 1


--3: TOP 3 VALUES OF TOTAL INVOICE
SELECT total FROM invoice
ORDER BY total DESC
LIMIT 3


--4: WHICH CITY HAS THE BEST CUSTOMER
SELECT SUM(total) AS total_invoice, billing_city
FROM invoice
GROUP BY billing_city
ORDER BY total_invoice DESC
LIMIT 1


--5: WHO IS THE BEST CUSTOMER
SELECT cus.customer_id,cus.first_name,cus.last_name, SUM(inv.total) AS invoice_total 
FROM invoice AS inv
JOIN customer AS cus
ON inv.customer_id = cus.customer_id
GROUP BY cus.customer_id
ORDER BY invoice_total DESC
LIMIT 1


--6: QUERY TO RETURN THE EMAIL, FIRST NAME, LAST NAME AND GENRE OF ALL 'ROCK' MUSIC LOVERS
SELECT DISTINCT cus.email, cus.first_name, cus.last_name, gnr.name AS genre_name
  FROM customer AS cus
JOIN invoice AS inv
  ON cus.customer_id = inv.customer_id
JOIN invoice_line AS inv_line
  ON inv_line.invoice_id = inv.invoice_id
JOIN track AS tck
  ON tck.track_id = inv_line.track_id
JOIN genre AS gnr
  ON tck.genre_id = gnr.genre_id  
WHERE gnr.name = 'Rock'
ORDER BY email

------OR------
SELECT DISTINCT email, first_name, last_name
FROM customer
JOIN invoice ON customer.customer_id = invoice.customer_id
JOIN invoice_line ON invoice.invoice_id = invoice_line.invoice_id
WHERE track_id IN(
    SELECT track_id FROM track
	JOIN genre ON track.genre_id = genre.genre_id
	WHERE genre.name LIKE 'Rock'
)
ORDER BY email



--7: WRITE A QUERY WHO HAVE WRITTEN THE ARTIST NAME AND TOTAL COUNT OF THE TOP 10 ROCK BANDS
SELECT artist.artist_id, artist.name, COUNT(artist.artist_id) AS number_of_songs 
 FROM artist
JOIN album2
  ON artist.artist_id = album2.artist_id
JOIN track
  ON album2.album_id = track.album_id 
JOIN genre
  ON track.genre_id = genre.genre_id  
WHERE genre.name LIKE 'Rock'
GROUP BY artist.artist_id
ORDER BY number_of_songs DESC
LIMIT 10 



--8: RETURN ALL THE TRACK NAMES THAT HAVE SONG LENGTH LONGER THAN AVG SONG LENGTH
-- RETURN THE NAME AND MILLISECONDS FOR EACH TRACK
-- ORDER BY THE SONG ALPHABETICALLY 
SELECT name, milliseconds
  FROM track
  WHERE milliseconds > (
    SELECT AVG(milliseconds) AS avg_track_length
	FROM track
  )
  ORDER BY milliseconds DESC


 
 --9: HOW MUCH SPEND BY EACH CUTOMERS ON ARTISTS
 -- RETURN CUSTOMER NAME, ARTIST NAME AND TOTAL SPENT
WITH best_selling_artist AS(
SELECT 
     artist.artist_id AS artist_id,
	 artist.name AS artist_name,
	 SUM(invoice_line.unit_price * invoice_line.quantity) AS total_sale
   FROM invoice_line
JOIN track
   ON invoice_line.track_id = track.track_id
JOIN album2
   ON track.album_id = album2.album_id 
JOIN artist
   ON  album2.artist_id = artist.artist_id
GROUP BY 1
ORDER BY 3
LIMIT 1
)

SELECT 
    c.customer_id,
	c.first_name,
	c.last_name,
	bsa.artist_name,
	SUM(il.unit_price * il.quantity) AS amount_spent
  FROM 	invoice AS i
JOIN customer c 
  ON c.customer_id = i.customer_id
JOIN invoice_line il
  ON il.invoice_id = i.invoice_id
JOIN track t
   ON t.track_id = il.track_id
JOIN album2 alb 
   ON alb.album_id = t.album_id
JOIN best_selling_artist bsa 
   ON bsa.artist_id = alb.artist_id
GROUP BY 1,2,3,4
ORDER BY 5 DESC



--10: WE WANT TO FIND OUT THE MOST POPULAR MUSIC GENRE FOR EACH COUNTRY
-- BASED ON HIGHEST AMOUNT OF PURCHASE
WITH popular_genre AS(
SELECT 
    COUNT(invoice_line.quantity) AS purchase,
	customer.country,
	genre.name,
	genre.genre_id,
   ROW_NUMBER() OVER(PARTITION BY customer.country ORDER BY COUNT(invoice_line.quantity)DESC) AS RowNo
   FROM invoice_line
JOIN invoice ON invoice.invoice_id = invoice_line.invoice_id
JOIN customer ON customer.customer_id = invoice.customer_id
JOIN track ON track.track_id = invoice_line.track_id
JOIN genre ON genre.genre_id = track.genre_id
GROUP BY 2,3,4
ORDER BY 2 ASC, 1 DESC
)
SELECT * FROM popular_genre WHERE RowNo <= 1


--11: THE CUSTOMER THAT HAS SPENT THE MOST ON MUSIC FOR EACH COUNTRY
-- RETURN THE COUNTRY ALONG WITH TOP CUSTOMER AND THEY SPENT
WITH customer_with_country AS(
SELECT 
    customer.customer_id,
	first_name,
	last_name,
	billing_country,
	SUM(total) AS total_spending,
	ROW_NUMBER() OVER(PARTITION BY billing_country ORDER BY SUM(total) DESC) AS RowNo
	FROM invoice
JOIN customer ON customer.customer_id = invoice.customer_id
GROUP BY 1,2,3,4
ORDER BY 4 ASC, 5 DESC	
)
SELECT * FROM customer_with_country WHERE RowNo <= 1

  
  



