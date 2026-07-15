#! /bin/bash

if [[ $1 == "test" ]]
then
  PSQL="psql --username=postgres --dbname=worldcuptest -t --no-align -c"
else
  PSQL="psql --username=freecodecamp --dbname=worldcup -t --no-align -c"
fi

# Do not change code above this line. Use the PSQL variable above to query your database.
tail -n +2 games.csv | while IFS="," read YEAR ROUND WINNER OPPONENT WINNER_GOALS OPPONENT_GOALS
do
  echo "$YEAR | $ROUND | $WINNER | $OPPONENT | $WINNER_GOALS | $OPPONENT_GOALS"

  winner_team_id=$($PSQL "select team_id from teams where name='$WINNER'")
  loser_team_id=$($PSQL "select team_id from teams where name='$OPPONENT'")
  if [[ -z $winner_team_id ]]
  then 
   $PSQL "insert into teams(name) values ('$WINNER')"
   winner_team_id=$($PSQL "select team_id from teams where name='$WINNER'")
  fi

  if [[ -z $loser_team_id ]]
  then 
   $PSQL "insert into teams(name) values ('$OPPONENT')"
   loser_team_id=$($PSQL "select team_id from teams where name='$OPPONENT'")
  fi


  # # Insert into games table
  $PSQL "INSERT INTO games(year, round,winner_id,opponent_id, winner_goals, opponent_goals)
         VALUES($YEAR, '$ROUND',$winner_team_id,$loser_team_id ,$WINNER_GOALS, $OPPONENT_GOALS);"

done