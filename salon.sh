#! /bin/bash
PSQL="psql --username=freecodecamp --dbname=salon -t -A -F"," -c"

echo -e "\n~~~MY SALON~~~\n"

# list available services with id and name
list_services() {
  $PSQL "SELECT service_id, name FROM services;" | while IFS="," read -r number service
  do
    echo "$number) $service"
  done
}

echo -e "\nWelcome to My Salon, how can I help you?\n"

list_services

read SERVICE_ID_SELECTED

while [[ -z "$($PSQL "SELECT service_id FROM services WHERE $SERVICE_ID_SELECTED = service_id")" ]]; do
  echo -e "\nI could not find that service. What would you like today?\n"
  list_services
  read SERVICE_ID_SELECTED
done

echo -e "\nWhat's your phone number?\n"

read CUSTOMER_PHONE

if [[ -z "$($PSQL "SELECT phone FROM customers WHERE '$CUSTOMER_PHONE' = phone")" ]]; then
  echo -e "\nI don't have a record for that phone number, what's your name?\n"
  read CUSTOMER_NAME
  $PSQL "INSERT INTO customers(phone, name) VALUES('$CUSTOMER_PHONE', '$CUSTOMER_NAME')" >/dev/null
else
  CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE '$CUSTOMER_PHONE' = phone")
fi

echo -e "\nWhat time would you like your cut, $CUSTOMER_NAME?\n"

read SERVICE_TIME

CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE '$CUSTOMER_NAME' = name")
SERVICE_NAME=$($PSQL "SELECT name FROM services WHERE $SERVICE_ID_SELECTED = service_id")
$PSQL "INSERT INTO appointments(customer_id, service_id, time) VALUES($CUSTOMER_ID, $SERVICE_ID_SELECTED, '$SERVICE_TIME')" >/dev/null

echo -e "\nI have put you down for a $SERVICE_NAME at $SERVICE_TIME, $CUSTOMER_NAME.\n"