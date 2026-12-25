-- | attoc-haskell: fail-closed scaffold. Prints its version; refuses every compilation request.
module Main (main) where

import System.Environment (getArgs)
import System.Exit (ExitCode (..), exitWith)
import System.IO (hPutStrLn, stderr)

main :: IO ()
main = do
  args <- getArgs
  case args of
    ["--version"] -> putStrLn "attoc-haskell 0.0.0-scaffold"
    _ -> do
      hPutStrLn stderr "ATTO-E-CAPABILITY-UNSUPPORTED: attoc-haskell is a scaffold; no Atto frontend or backend is implemented yet"
      exitWith (ExitFailure 2)
