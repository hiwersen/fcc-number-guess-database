#! /bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess --no-align --tuples-only -tc"

START() {
  SECRET_NUMBER=$(( RANDOM % 1000 + 1 ))
  # echo $SECRET_NUMBER

  GET_USER
  GUESS
}

GET_USER() {
  echo "Enter your username:"
  read USERNAME

  USER_ID=$($PSQL "SELECT user_id FROM users WHERE username='$USERNAME';")

  if [[ -z $USER_ID ]]
  then
    CREATE_USER
  else
    GAMES_RESULT=$($PSQL "SELECT COUNT(game_id), MIN(number_of_guesses) FROM users LEFT JOIN games USING(user_id) WHERE user_id=$USER_ID;")
    IFS='|' read -r GAMES_PLAYED BEST_GAME <<< $GAMES_RESULT
    echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
  fi
}

CREATE_USER() {
  USER_ID=$($PSQL "WITH inserted AS (INSERT INTO users(username) VALUES('$USERNAME') RETURNING user_id) SELECT user_id FROM inserted;" 2> /dev/null)

  until [[ -n $USER_ID ]]
  do
    echo "Please provide a valid and unique username of up to 22 characters:"
    read USERNAME

    USER_ID=$($PSQL "WITH inserted AS (INSERT INTO users(username) VALUES('$USERNAME') RETURNING user_id) SELECT user_id FROM inserted;" 2> /dev/null)
  done

  echo "Welcome, $USERNAME! It looks like this is your first time here."
}

GUESS() {
  echo "Guess the secret number between 1 and 1000:"
  read GUESS_NUMBER

  NUMBER_OF_GUESSES=1

  until [[ $GUESS_NUMBER -eq $SECRET_NUMBER ]]
  do

    until [[ $GUESS_NUMBER =~ ^[0-9]+$ ]]
    do
      echo "That is not an integer, guess again:"
      read GUESS_NUMBER
    done

    if [[ $GUESS_NUMBER -ne $SECRET_NUMBER ]]
    then

      if [[ $GUESS_NUMBER -gt $SECRET_NUMBER ]]
      then
        echo "It's lower than that, guess again:"
        read GUESS_NUMBER
      else
        echo "It's higher than that, guess again:"
        read GUESS_NUMBER
      fi

      (( NUMBER_OF_GUESSES++ ))
    fi

  done

  echo "You guessed it in $NUMBER_OF_GUESSES tries. The secret number was $SECRET_NUMBER. Nice job!"

  $PSQL "INSERT INTO games(number_of_guesses, user_id) VALUES($NUMBER_OF_GUESSES, $USER_ID);" > /dev/null
}

START