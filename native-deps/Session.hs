{-# LANGUAGE ForeignFunctionInterface #-}
module Main (main) where

import Foreign (Ptr, allocaBytes, withArray, withMany)
import Foreign.C (CInt(..), CSize(..), CString, withCString, peekCString)
import System.Environment (getArgs)
import System.Exit (die)

foreign import ccall safe "atto_check_session_v1"
  check :: CInt -> Ptr CString -> CString -> CSize -> IO CInt

-- All strings embedded in IR are either constant or validated ASCII.
literal :: String -> String -> String
literal name value = "@" ++ name ++ " = private constant [" ++
  show (length value + 1) ++ " x i8] c\"" ++ value ++ "\\00\""

emit :: String -> String -> String
emit digest plan = unlines
  [ literal "pkg" "archive_store", literal "sym" "session_blocking"
  , literal "digest" digest, literal "plan" plan
  , "declare i32 @atto_native_launch_session(i32, ptr, ptr, ptr, ptr, ptr)"
  , "define i32 @main(i32 %argc, ptr %argv) {"
  , "  %rc = call i32 @atto_native_launch_session(i32 %argc, ptr %argv, ptr @pkg, ptr @sym, ptr @digest, ptr @plan)"
  , "  ret i32 %rc", "}" ]

main :: IO ()
main = do
  args <- getArgs
  let reject = die "ATTO-E-BACKEND-SESSION"
  case args of
    ["--native-session-v1","regular","archive_store","session_blocking",digest,_]
      | length digest == 64 && all (\c -> c `elem` ("0123456789abcdef" :: String)) digest ->
        withMany withCString ("attoc-haskell":args) $ \strings ->
        withArray strings $ \argv -> allocaBytes 196 $ \out -> do
          status <- check 7 argv out 196
          if status /= 0 then reject else peekCString out >>= putStr . emit digest
    _ -> reject
