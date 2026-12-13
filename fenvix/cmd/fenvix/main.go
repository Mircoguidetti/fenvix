// Comando fenvix: un solo binario con tre sottocomandi (nodo, controller, guardia).
// Per ora è attivo solo "controller"; "nodo" e "guardia" arrivano con i passi B6 e B3.
package main

import (
	"fmt"
	"os"
)

const uso = "uso: fenvix <nodo|controller|guardia> [opzioni]"

func main() {
	if len(os.Args) < 2 {
		fmt.Fprintln(os.Stderr, uso)
		os.Exit(2)
	}
	var err error
	switch os.Args[1] {
	case "controller":
		err = avviaController(os.Args[2:])
	case "nodo", "guardia":
		err = fmt.Errorf("sottocomando %q non ancora costruito (passi B6 e B3)", os.Args[1])
	default:
		fmt.Fprintln(os.Stderr, uso)
		os.Exit(2)
	}
	if err != nil {
		fmt.Fprintln(os.Stderr, "fenvix:", err)
		os.Exit(1)
	}
}
