#! /bin/bash

PSQL="psql --username=freecodecamp --dbname=salon -t --no-align -c"

echo -e "\n~~~~~ MY SALON ~~~~~\n"

# Mostra i servizi disponibili
GET_SERVICES() {
  SERVICES=$($PSQL "SELECT service_id || ') ' || name FROM services ORDER BY service_id")
  echo "$SERVICES"
}

GET_SERVICES

# Richiede un servizio valido
while true
do
  echo -e "\nWhat would you like to book?"
  read SERVICE_ID_SELECTED

  # Controlla se il servizio esiste
  SERVICE_NAME=$($PSQL "SELECT name FROM services WHERE service_id = $SERVICE_ID_SELECTED" 2>/dev/null)

  if [[ -n $SERVICE_NAME ]]
  then
    break
  else
    GET_SERVICES
  fi
done

# Richiede il numero di telefono
echo -e "\nWhat's your phone number?"
read CUSTOMER_PHONE

# Cerca il cliente nel database
CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone = '$CUSTOMER_PHONE'")

# Se il cliente non esiste, lo registra
if [[ -z $CUSTOMER_ID ]]
then
  echo -e "\nWhat's your name?"
  read CUSTOMER_NAME

  INSERT_CUSTOMER=$($PSQL "INSERT INTO customers(phone, name) VALUES('$CUSTOMER_PHONE', '$CUSTOMER_NAME')")

  # Recupera il customer_id appena creato
  CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone = '$CUSTOMER_PHONE'")
else
  # Recupera il nome del cliente esistente
  CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE customer_id = $CUSTOMER_ID")
fi

# Richiede l'orario
echo -e "\nWhat time would you like your $SERVICE_NAME, $CUSTOMER_NAME?"
read SERVICE_TIME

# Inserisce l'appuntamento
INSERT_APPOINTMENT=$($PSQL "INSERT INTO appointments(customer_id, service_id, time) VALUES($CUSTOMER_ID, $SERVICE_ID_SELECTED, '$SERVICE_TIME')")

# Conferma la prenotazione
echo -e "\nI have put you down for a $SERVICE_NAME at $SERVICE_TIME, $CUSTOMER_NAME."