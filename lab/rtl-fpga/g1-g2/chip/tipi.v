// Chip di prova di G1, scritto da noi (revisori del giro 3): porte dichiarate con un tipo con nome, che nell'albero
// del simulatore non ha l'intervallo: typedef in un package ([8:1]), typedef di un typedef ([0:7]), enum ([0:2]), parametro
// di tipo ([0:3]), typedef signed ([5:2]) e una porta [0:0]. Il guscio deve avere gli stessi intervalli e segni (un bit
// letto con il nome gerarchico, `dut.qb[0]`, deve essere lo stesso).
package tipi_pk;
  typedef logic [8:1] p8;
  typedef logic [0:7] t8;
  typedef t8 t8b;
  typedef enum logic [0:2] {E0 = 3'd0, E1 = 3'd1, E5 = 3'd5, E6 = 3'd6} e_t;
  typedef logic signed [5:2] ts;
endpackage
module tipi import tipi_pk::*; #(parameter type T = logic [0:3]) (
  input clk,
  input p8 a,
  output p8 qa,
  output t8b qb,
  output e_t qe,
  output T qt,
  output ts qs,
  output logic [0:0] q1
);
  always @(posedge clk) begin
    qa <= a;
    qb <= {a[1], a[8:2]};
    qe <= a[1] ? E5 : (a[2] ? E6 : E1);
    qt <= qt + 4'(a[3]);
    qs <= qs - 4'sd3;
    q1 <= q1 ^ a[4];
  end
endmodule
