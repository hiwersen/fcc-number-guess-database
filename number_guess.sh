#! /bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess --no-align --tuples-only -tc"

START() {
  SECRET_NUMBER=$(( RANDOM % 1000 + 1 ))
  # echo $SECRET_NUMBER

  GET_USER
}

GET_USER() {
  echo "Enter your username:"
  read USERNAME

  USER_ID=$($PSQL "SELECT user_id FROM users WHERE username='$USERNAME';")

  if [[ -z $USER_ID ]]
  then
    CREATE_USER
  else
    echo "Welcome back, $USERNAME! You have played <games_played> games, and your best game took <best_game> guesses."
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

START