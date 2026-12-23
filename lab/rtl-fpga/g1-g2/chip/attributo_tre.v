// Chip di prova di G1 (revisore gstack del giro 17): come chip/registro_fisso.v, con il dato
// che passa da un `(* keep, parallel_case, full_case = 1 *)`. Il confronto a ingressi a caso non ci arriva mai; il simulatore
// ignora l'attributo e genera.py lo toglie prima del convertitore, così il guscio fa come il chip (banco/tb_registro.sv).
module rb(clk, rst, we, addr, wdata, q);
  input clk, rst, we;
  input [31:0] addr;
  input [7:0] wdata;
  output [7:0] q;
  reg [7:0] q = 8'h00;
  reg [7:0] w;
  always @* begin
    w = 8'h00;
    (* keep, parallel_case, full_case = 1 *)
    case (1'b1)
      wdata[0]: w = 8'h11;
      wdata[1]: w = 8'h22;
    endcase
  end
  always @(posedge clk)
    if (rst) q <= 8'h00;
    else if (we && addr == 32'h4000_0010) q <= w;
endmodule
