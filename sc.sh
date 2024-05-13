#!/bin/bash

# Author           : Mateusz Formela
# Created On       : 20.04.2024
# Last Modified By : Mateusz Formela
# Last Modified On : 17.05.2024
# Version          : 1.0
#
# Description      :
#
# Pakowanie i rozpakowywanie plikoe w zenity
# Uzytkownik wskaze programowi pliki a nastepnie wybierze czy dany
# plik ma zostac rozpakowany czy spakowany
# mozliwosc wyboru poziomu kompresji
# mozliwosc sparawdzenia zawartosci archiwum/spakowanego pliku
# mozliwosc wyszukiwania frazy w plikach zawartych w archiwum
#
# Licensed under GPL (see /usr/share/common-licenses/GPL for more details
# or contact # the Free Software Foundation for a copy)



##################################################################################
# wczytanie sciezki do pliku
##################################################################################
Get_file_path()
{
  FILE_PATH=`zenity --entry --title "Wyszukiwanie wzorca" --text "Podaj sciezke" `
}
##################################################################################
# wybor sciezki do pliku
##################################################################################
Choose_file_path()
{
  FILE_PATH=`zenity --file-selection`
}



##################################################################################
##################################################################################
# grupa funkcji obslugujaca kompresje i pakowanie plikow
#
##################################################################################
##################################################################################

##################################################################################
# wybor sposobu kompresji
##################################################################################
Choose_compress_way()
{

}

##################################################################################
# wyswietlenie menu pakowania
##################################################################################
Display_compress_file_menu()
{
  search_menu=("1. Podaj sciezke do archiwum, folderu lub pliku"
  "2. Wybierz plik"
  "3. Wybierz sposob kompresji"
  "4. kompresuj"
  "5. cofnij do menu glownego")

  OPCJA_SEARCH_MENU=`zenity --list --title "Wyszukiwanie wzorca" --text "Wybierz co checsz zrobic $DISPLAY_TEXT" --column=Menu "${search_menu[@]}" --height 500 ` #&> /dev/null`
}

##################################################################################
# funkcja zajmujaca sie wyswietleniem menu oraz kompresja plikow
##################################################################################
Compress_files()
{
  FILE_PATH="/"
  OPCJA_SEARCH_MENU="-"
  COMPRESS_COMAND=""
  until [ "$OPCJA_SEARCH_MENU" = "5. cofnij do menu glownego" ] || [ "$OPCJA_SEARCH_MENU" = "" ] ;
  do
    DISPLAY_TEXT="\nSciezka do pliku: $FILE_PATH \nSzukana fraza: $SEARCH_TEXT"
    Display_compress_file_menu
    case $OPCJA_SEARCH_MENU in
      "1. Podaj sciezke do archiwum, folderu lub pliku") Get_file_path;;
      "2. Wybierz plik") Choose_file_path;;
      "3. Wybierz sposob kompresji") Choose_compress_way;;
      "4. kompresuj") Compress;;
    esac
  done
  OPCJA_START_MENU="-"
}




Extract_files()
{
  echo
}




##################################################################################
##################################################################################
# grupa funkcji obslugujaca wyszukiwanie wzorca
#
##################################################################################
##################################################################################

##################################################################################
# wyswietlenie menu wyszukiwania
##################################################################################
Display_search_file_menu()
{
  search_menu=("1. Podaj sciezke do archiwum, folderu lub pliku" 
  "2. Wybierz plik" 
  "3. Podaj fraze ktora ma byc wyszukana" 
  "4. wyszukaj"
  "5. cofnij do menu glownego")
  
  OPCJA_SEARCH_MENU=`zenity --list --title "Wyszukiwanie wzorca" --text "Wybierz co checsz zrobic $DISPLAY_TEXT" --column=Menu "${search_menu[@]}" --height 500 ` #&> /dev/null`
}
##################################################################################
# wczytanie szukanej frazy
##################################################################################
Get_text_to_search()
{
  SEARCH_TEXT=`zenity --entry --title "Wyszukiwanie wzorca" --text "Podaj szukana fraze" `
}

Search()
{
  OPTION1=""
  zenity --question --title "Wyszukiwanie wzorca" --text "Czy chesz wyswietlic nazwy plikow ktore zawieraja szukany tekst"
  if [ $? == 0 ]; then
    OPTION1="-H"
  fi
  OPTION2=""
  zenity --question --title "Wyszukiwanie wzorca" --text "Czy chesz wyswietlic numery lini w ktorych znajduje sie szukany tekst"
  if [ $? == 0 ]; then
    OPTION2="-n"
  fi
  OPTION3=""
  zenity --question --title "Wyszukiwanie wzorca" --text "Czy chesz pominac wielkosc liter dla wyszukiwanej frazy"
  if [ $? == 0 ]; then
    OPTION3="-i"
  fi
  

  COMAND="zgrep -a $OPTION1 $OPTION2 $OPTION3 $SEARCH_TEXT $FILE_PATH "

  eval "$COMAND" | zenity --text-info --height 700  --width 500
}

##################################################################################
# funkcja zajmujaca sie wyswietleniem menu oraz wyszukiwaniem wzorca w pliku
##################################################################################
Search_in_compress_file()
{
  SEARCH_TEXT=""
  FILE_PATH="/"
  OPCJA_SEARCH_MENU="-"
  until [ "$OPCJA_SEARCH_MENU" = "5. cofnij do menu glownego" ] || [ "$OPCJA_SEARCH_MENU" = "" ] ;
  do
    DISPLAY_TEXT="\nSciezka do pliku: $FILE_PATH \nSzukana fraza: $SEARCH_TEXT"
    Display_search_file_menu
    case $OPCJA_SEARCH_MENU in
      "1. Podaj sciezke do archiwum, folderu lub pliku") Get_file_path;;
      "2. Wybierz plik") Choose_file_path;;
      "3. Podaj fraze ktora ma byc wyszukana") Get_text_to_search;;
      "4. wyszukaj") Search;; 
    esac
  done
  OPCJA_START_MENU="-"
}





##################################################################################
# wyswietlenie startowego menu programu
##################################################################################
Display_start_menu()
{
	start_menu=("1. Spakowac plik" "2. Rozpakowac plik" "3. Wyszukaj wzorzec w spakowanuym pliku" "4. Zakonczyc program")

  OPCJA_START_MENU=`zenity --list --title "Duzy skrypt" --text "Wybierz co checsz zrobic" --column=Menu "${start_menu[@]}" --height 500 ` #&> /dev/null`
}

##################################################################################
# glowna petla programu, wybur ogolnych opcji oraz obsluga wyjscia z programu
##################################################################################
OPCJA_START_MENU="-"
until [ "$OPCJA_START_MENU" = "4. Zakonczyc program" ] || [ "$OPCJA_START_MENU" = "" ] ;
do
    Display_start_menu

    case $OPCJA_START_MENU in
      "1. Spakowac plik") Compress_files ;;
      "2. Rozpakowac plik") Extract_files;;
      "3. Wyszukaj wzorzec w spakowanuym pliku") Search_in_compress_file;;
    esac
    echo "$OPCJA"
done
