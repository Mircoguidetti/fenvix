// indice costante fuori misura (parametro)
module ix1 #(parameter P=33, parameter N=4)(input clk, input [31:0] v, input [25:0] u, output reg a, output reg b, output reg [3:0] c, output reg [3:0] d, output reg e);
  always @(posedge clk) begin
    a <= v[P];           // 33 -> Verilator bit 1?
    b <= v[N-5];         // -1
    c <= v[P -: 4];      // 33..30
    d <= v[N-6 +: 4];    // -2..1
    e <= u[P];
  end
endmodule
