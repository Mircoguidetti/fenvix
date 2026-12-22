// Chip di prova di G2: due istanze di un sotto-modulo con un registro e una memoria, per avere nomi con il percorso
// (nel FNX-IR con `/`, nei banchi SystemVerilog con `.`).
module conta (input clk, input rst, input [7:0] d, input [1:0] a, output reg [7:0] q);
  reg [7:0] m [0:3];
  always @(posedge clk) begin
    if (rst) q <= 8'd0; else q <= q + d;
    m[a] <= d ^ q;
  end
endmodule
module gerarchia (input clk, input rst, input [7:0] d0, input [7:0] d1, input [1:0] a, output [7:0] q0, output [7:0] q1);
  conta u0 (.clk(clk), .rst(rst), .d(d0), .a(a), .q(q0));
  conta u1 (.clk(clk), .rst(rst), .d(d1), .a(a), .q(q1));
endmodule
