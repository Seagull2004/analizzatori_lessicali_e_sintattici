-- Una semplice funzione che calcola il quadrato di un numero
square :: Int -> Int
square x = x * x  -- commento inline: moltiplico x per se stesso

{- Commento annidato di esempio:
   Qui spieghiamo cosa fa la funzione `sumList`.
   Possiamo anche annidare ulteriori commenti, come:
   {-
      Questo è un commento *annidato* dentro un commento più grande!
      Non accade niente di speciale, ma dimostra la funzionalità.
   -}
-}
sumList :: [Int] -> Int
sumList [] = 0                   -- caso base
sumList (x:xs) = x + sumList xs  -- somma ricorsiva della lista

main :: IO ()
main = do
    putStrLn ("Quadrato di 5: " ++ show (square 5))
    putStrLn ("Somma di [1,2,3,4]: " ++ show (sumList [1,2,3,4]))

