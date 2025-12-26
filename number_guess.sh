#!/bin/bash
PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"
NUMBER_TO_GUESS=$(( $RANDOM % 1000 + 1))
number_of_guesses=0
GAMES=0

echo Enter your username:
read USERNAME
USER_RESULT=$($PSQL "SELECT * FROM users where name='$USERNAME'")
if [[ -z $USER_RESULT ]]
then
  echo "Welcome, $USERNAME! It looks like this is your first time here."
  USER_INSERT=$($PSQL "insert into users(name) values('$USERNAME');")
else
  echo $USER_RESULT | while IFS="|" read USER_ID NAME BEST_GAME GAMES_PLAYED
  do
    echo "Welcome back, $NAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
    GAME=$GAMES_PLAYED
  done
fi
echo "Guess the secret number between 1 and 1000:"

while true
do
  read NUMBER
  while ! [[ $NUMBER =~ ^[0-9]+$ ]]; do
    echo "That is not an integer, guess again:"
    read NUMBER
  done
  ((number_of_guesses++))
  
  if [ $NUMBER -gt $NUMBER_TO_GUESS ];
  then
    echo "It's lower than that, guess again:"
    continue
  fi

  if [ $NUMBER -lt $NUMBER_TO_GUESS ];
  then
    echo "It's higher than that, guess again:"
    continue
  fi

  if [ $NUMBER -eq $NUMBER_TO_GUESS ];
  then
    break
  fi

done
echo "You guessed it in $number_of_guesses tries. The secret number was $NUMBER_TO_GUESS. Nice job!"
((GAME++))
USER_UPDATE=$($PSQL "update users set games_played=$GAME where name='$USERNAME'")
if  [[ -z $BEST_GAME ]] || [ $number_of_guesses -lt $BEST_GAME ]
then
  USER_UPDATE=$($PSQL "update users set best_game=$number_of_guesses where name='$USERNAME'")
fi



