
#!/bin/bash

# Author : Mateusz Formela
# Created On : 20.04.2024
# Last Modified By : Mateusz Formela
# Last Modified On : 17.05.2024
# Version : 1.0
#
# Description :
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
# obsluga parametruow startowych programu
##################################################################################
show_version_info() {
    echo "Program do pakowanie i odpakowywania plików,"
    echo "nsprawdzania zawartosci oraz wyszukiwania frazy w archiwum"
    echo "Autor: Mateusz Formela"
    echo "Wersja: 1.0"
}
show_help() {
    echo "Opcje:"
    echo "  -v          Wyświetla informacje o wersji i autorze."
    echo "  -h          Wyświetla krótką pomoc."
}
while getopts ":vh" option; do
    case $option in
        v)
            show_version_info
            exit
            ;;
        h)
            show_help
            exit
            ;;
        \?)
            echo "Nieprawidłowa opcja: -$OPTARG" >&2
            show_help
            exit 1
            ;;
    esac
done

##################################################################################
# wczytanie sciezki do pliku
##################################################################################
Get_file_path()
{
FILE_PATH=`zenity --entry --title "" --text "Podaj sciezke" `
}
##################################################################################
# wybor sciezki do pliku
##################################################################################
Choose_file_path()
{
FILE_PATH=`zenity --file-selection -`
}
##################################################################################
# wczytanie sciezki do pliku
##################################################################################
Get_directory_path()
{
TARGET_PATH=`zenity --entry --title " " --text "Podaj sciezke" `
}
##################################################################################
# wybor sciezki do pliku
##################################################################################
Choose_directory_path()
{
TARGET_PATH=`zenity --file-selection --directory`
}

#################################################################################
# wybor sciezki do archiwum
##################################################################################
Choose_arch_path()
{
FILE_PATH=`zenity --file-selection --file-filter=""*.tar"  "*.tar.gz"  "*.zip""`
}













##################################################################################s
##################################################################################
# grupa funkcji obslugujaca kompresje i pakowanie plikow
#
##################################################################################
##################################################################################

##################################################################################
# pakowanie do archiwum
##################################################################################
Pack()
{
  if [ -d $FILE_PATH ]; then

        COMPRESS_COMAND="tar -cvf $TARGET_PATH'/'$ARCH_NAME.tar $FILE_PATH"
        eval $COMPRESS_COMAND
    else
        zenity --warning --text "Tylko foldery dozwolone"
    fi
}

##################################################################################
# kompresja z uzyciem TAR
##################################################################################
Tar_compress()
{
    if [ -d $FILE_PATH ]; then

        COMPRESS_COMAND="tar -zcvf $TARGET_PATH'/'$ARCH_NAME.tar.gz $FILE_PATH"
        eval $COMPRESS_COMAND
    else
        zenity --warning --text "Tylko foldery dozwolone"
    fi
}
##################################################################################
# kompresja z uzyciem ZIP
##################################################################################
Zip_compress()
{
    COMPRESS_LEVEL=`zenity --scale --text="Wybierz poziom kompresji"  --max-value=9  --value=5`
    if [ $? = 1 ]; then
      echo
    fi
    if [ $? = 0 ]; then
      COMPRESS_COMAND="zip -$COMPRESS_LEVEL $TARGET_PATH'/'$ARCH_NAME $FILE_PATH"
        eval $COMPRESS_COMAND
    fi

}

##################################################################################
# wybor sposobu kompresji
##################################################################################
Choose_compress_way()
{
    COMPRESS_METHOD=""
    menu=("1. kompresuj folder(tar)" "2. kompresuj plik lub folder(zip)" )
    COMPRESS_METHOD=`zenity --list --title "Kompresja" --text "Wybierz metode" --column=Menu "${menu[@]}" --height 500 `

}
Compress()
{
    if [ -e $FILE_PATH ]; then
        Choose_compress_way

        if [ "$COMPRESS_METHOD" = "1. kompresuj folder(tar)" ]; then
            Tar_compress
        fi

        if [ "$COMPRESS_METHOD" = "2. kompresuj plik lub folder(zip)" ]; then
            Zip_compress
        fi
    else
        zenity --warning --text "Nie ma takiego folderu lub pliku"
    fi
}

##################################################################################
# wyswietlenie menu pakowania
##################################################################################
Display_compress_file_menu()
{
search_menu=("1. Podaj sciezke do folderu lub pliku"
"2. Wybierz plik"
"3. Podaj gdzie umiescic archiwum"
"4. Wybierz folder do umieszczenia archiwum"
"5. Podaj nazwe archiwum"
"6. Spakuj plik"
"7. Kompresuj plik"
"8. cofnij do menu glownego")

OPCJA_SEARCH_MENU=`zenity --list --title "Kompresja pliku" --text "WYBIERZ CO ZROBIC:\n $DISPLAY_TEXT" --column=Menu "${search_menu[@]}" --height 500 ` #&> /dev/null`
}

##################################################################################
# funkcja zajmujaca sie pakowaniem oraz kompresja plikow
##################################################################################
Compress_files()
{
FILE_PATH="/"
TARGET_PATH="."
OPCJA_SEARCH_MENU="-"
COMPRESS_COMAND=""
ARCH_NAME="arch"

until [ "$OPCJA_SEARCH_MENU" = "8. cofnij do menu glownego" ] || [ "$OPCJA_SEARCH_MENU" = "" ] ;

do
DISPLAY_TEXT="\nSciezka do pliku: $FILE_PATH \nSciezka docelowa dla archiwum: $TARGET_PATH \nNazwa archiwum: $ARCH_NAME"
Display_compress_file_menu

case $OPCJA_SEARCH_MENU in
"1. Podaj sciezke do folderu lub pliku") Get_file_path;;
"2. Wybierz plik") Choose_file_path;;
"3. Podaj gdzie umiescic archiwum") Get_directory_path;;
"4. Wybierz folder do umieszczenia archiwum") Choose_directory_path;;
"5. Podaj nazwe archiwum") ARCH_NAME=`zenity --entry --title "Pakowanie plikow" --text "Podaj nazwe archiwum" `;;
"6. Spakuj plik") Pack;;
"7. Kompresuj plik") Compress;;
esac

if [ "$FILE_PATH" = "" ]; then
    FILE_PATH="/"
fi
if [ "$TARGET_PATH" = "" ]; then
    TARGET_PATH="."
fi
if [ "$ARCH_NAME" = "" ]; then
    ARCH_NAME="arch"
fi
done
OPCJA_START_MENU="-"
}









##################################################################################s
##################################################################################
# grupa funkcji obslugujaca rozpakowywanie plikow
#
##################################################################################
##################################################################################

#################################################################################
# zapytanie czy usunac archiwum po rozpakowaniu
##################################################################################
Do_delete()
{
    zenity --question --title "Rozpakowywanie" --text "Czy chcesz usunac archiwum"
        if [ $? == 0 ]; then
        DELETE_ARCH="YES"
        fi
}

#################################################################################
# rozpakowanie archiwum
##################################################################################
UnPack()
{
    if [ -e $FILE_PATH ]; then
        FILE_NAME=$(basename "$FILE_PATH")
        EXTENSION="${FILE_NAME##*.}"

        DELETE_ARCH="NO"
        if [ "$EXTENSION" = "gz" ]; then
            Do_delete
            COMAND="tar -xzvf $FILE_PATH -C $TARGET_PATH"

        elif [ "$EXTENSION" = "tar" ]; then
            Do_delete
            COMAND="tar -xvf $FILE_PATH -C $TARGET_PATH"

        elif [ "$EXTENSION" = "zip" ] ; then
            Do_delete
            COMAND="unzip $FILE_PATH -d $TARGET_PATH"
        else
            zenity --warning --text "Wskazany plik to nie archiwum"
        fi

        eval $COMAND
        if [ "$DELETE_ARCH" = "YES" ]; then
            rm $FILE_PATH
        fi

    else
        zenity --warning --text "Takie archiwum nie istnieje"
    fi
}

##################################################################################
# wyswietlenie menu rozpakowywania
##################################################################################
Display_extracts_file_menu()
{
search_menu=("1. Podaj sciezke do folderu lub pliku"
"2. Wybierz plik"
"3. Podaj gdzie umiescic archiwum"
"4. Wybierz folder do umieszczenia archiwum"
"5. Wypakuj plik"
"6. cofnij do menu glownego")

OPCJA_MENU=`zenity --list --title "Rozpakowywanie archiwum" --text "WYBIERZ CO ZROBIC:\n $DISPLAY_TEXT" --column=Menu "${search_menu[@]}" --height 500 ` #&> /dev/null`
}
##################################################################################
# funkcja zajmujaca sie rozpakowywaniem plikow
##################################################################################
Extract_files()
{
FILE_PATH="/"
TARGET_PATH="."
OPCJA_MENU="-"
COMPRESS_COMAND=""
DELETE_ARCH=""
until [ "$OPCJA_MENU" = "6. cofnij do menu glownego" ] || [ "$OPCJA_MENU" = "" ] ;
do
DISPLAY_TEXT="\nSciezka do archiwum: $FILE_PATH \nSciezka docelowa dla wypakowanych plikow: $TARGET_PATH"
Display_extracts_file_menu
case $OPCJA_MENU in
"1. Podaj sciezke do folderu lub pliku") Get_file_path;;
"2. Wybierz plik") Choose_arch_path;;
"3. Podaj gdzie umiescic archiwum") Get_directory_path;;
"4. Wybierz folder do umieszczenia archiwum") Choose_directory_path;;
"5. Wypakuj plik") UnPack;;
esac
echo
if [ "$FILE_PATH" = "" ]; then
    FILE_PATH="/"
fi
if [ "$TARGET_PATH" = "" ]; then
    TARGET_PATH="."
fi
done
OPCJA_START_MENU="-"
}













##################################################################################
##################################################################################
# grupa funkcji obslugujaca wyswietlania zawartosci archiwum
#
##################################################################################
##################################################################################

#################################################################################
# wyswietlenie zawartosci archiwum
##################################################################################
Schow_files_in_arch()
{
    if [ -e $FILE_PATH ]; then
        FILE_NAME=$(basename "$FILE_PATH")
        EXTENSION="${FILE_NAME##*.}"

        if [ "$EXTENSION" = "gz" ]; then
            VIEW_COMAND="tar -tvf $FILE_PATH "

        elif [ "$EXTENSION" = "tar" ]; then

            VIEW_COMAND="tar -tvf $FILE_PATH "

        elif [ "$EXTENSION" = "zip" ] ; then

            VIEW_COMAND="zip -sf $FILE_PATH "
        else
            zenity --warning --text "Wskazany plik to nie archiwum"
            return
        fi

        eval $VIEW_COMAND | zenity --text-info --title "Zawartosc $FILE_NAME:" --height 700 --width 500


    else
        zenity --warning --text "Takie archiwum nie istnieje"
    fi
}


##################################################################################
# wyswietlenie menu sprawdzania zawartosci
##################################################################################
Displays_files_in_archived_menu()
{
search_menu=("1. Podaj sciezke do archiwum"
"2. Wybierz archiwum"
"3. Pokaz zawartosc"
"4. cofnij do menu glownego")

OPCJA_MENU=`zenity --list --title "Zawartosc archiwum" --text "WYBIERZ CO ZROBIC:\n $DISPLAY_TEXT" --column=Menu "${search_menu[@]}" --height 500 ` #&> /dev/null`
}
##################################################################################
# funkcja zajmujaca sie parawdzeniem zawartosci archiwum
##################################################################################
Displays_files_in_archived()
{
FILE_PATH="/"
OPCJA_MENU="-"
VIEW_COMAND=""
until [ "$OPCJA_MENU" = "4. cofnij do menu glownego" ] || [ "$OPCJA_MENU" = "" ] ;
do
DISPLAY_TEXT="\nSciezka do archiwum: $FILE_PATH"
Displays_files_in_archived_menu
case $OPCJA_MENU in
"1. Podaj sciezke do archiwum") Get_file_path;;
"2. Wybierz archiwum") Choose_arch_path;;
"3. Pokaz zawartosc") Schow_files_in_arch;;
esac
echo
if [ "$FILE_PATH" = "" ]; then
    FILE_PATH="/"
fi
if [ "$TARGET_PATH" = "" ]; then
    TARGET_PATH="."
fi
done
OPCJA_START_MENU="-"
}













##################################################################################
##################################################################################
# grupa funkcji obslugujaca wyszukanie wzorca w tekscie
#
##################################################################################
##################################################################################

##################################################################################
# wczytanie szukanej frazy
##################################################################################
Get_text_to_search()
{
SEARCH_TEXT=`zenity --entry --title "Wyszukiwanie wzorca" --text "Podaj szukana fraze" `
}

#################################################################################
# wyszukiwanie wzorca w archiwum
##################################################################################
Search()
{
if [ -e $FILE_PATH ]; then
    if [ $SEARCH_TEXT != ""  ]; then
        FILE_NAME=$(basename "$FILE_PATH")
        EXTENSION="${FILE_NAME##*.}"
        if [ "$EXTENSION" = "zip" ] ; then
            zenity --warning --text "Mozna przeszukiwac tylko pojedyncze pliki w archiwum zip"
            COMAND="zipgrep $SEARCH_TEXT $FILE_PATH"
        else
            OPTION1=""
            zenity --question --title "Wyszukiwanie wzorca" --text "Czy chesz wyswietlic nazwy plikow ktore zawieraja szukany tekst"
            if [ $? == 0 ]; then
            OPTION1="-H"
            fi
            OPTION2=""
            zenity --question --title "Wyszukiwanie wzorca" --text "Czy chesz wyswietlic        numery lini w ktorych znajduje sie szukany tekst"
            if [ $? == 0 ]; then
            OPTION2="-n"
            fi
            OPTION3=""
            zenity --question --title "Wyszukiwanie wzorca" --text "Czy chesz pominac wielkosc liter dla wyszukiwanej frazy"
            if [ $? == 0 ]; then
            OPTION3="-i"
            fi

            COMAND="zgrep -a $OPTION1 $OPTION2 $OPTION3 $SEARCH_TEXT $FILE_PATH "
        fi

        eval "$COMAND" | zenity --text-info --height 700 --width 500
    else
        zenity --warning --text "Nie podano frazy do wyszukania"
    fi
else
    zenity --warning --text "Nie ma takiego folderu lub pliku"
fi
}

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

if [ "$FILE_PATH" = "" ]; then
    FILE_PATH="/"
fi

done
OPCJA_START_MENU="-"
}












##################################################################################
# wyswietlenie startowego menu programu
##################################################################################
Display_start_menu()
{
start_menu=("1. Spakowac plik" "2. Rozpakowac plik" "3. Wyswietlic pliki w archiwum"  "4. Wyszukaj wzorzec w spakowanuym pliku" "5. Zakonczyc program")

OPCJA_START_MENU=`zenity --list --title "Duzy skrypt" --text "Wybierz co checsz zrobic" --column=Menu "${start_menu[@]}" --height 500 ` #&> /dev/null`
}

##################################################################################
# glowna petla programu, wybur ogolnych opcji oraz obsluga wyjscia z programu
##################################################################################
OPCJA_START_MENU="-"
until [ "$OPCJA_START_MENU" = "5. Zakonczyc program" ] || [ "$OPCJA_START_MENU" = "" ] ;
do
Display_start_menu

case $OPCJA_START_MENU in
"1. Spakowac plik") Compress_files ;;
"2. Rozpakowac plik") Extract_files;;
"3. Wyswietlic pliki w archiwum")  Displays_files_in_archived ;;
"4. Wyszukaj wzorzec w spakowanuym pliku") Search_in_compress_file;;
esac

done
