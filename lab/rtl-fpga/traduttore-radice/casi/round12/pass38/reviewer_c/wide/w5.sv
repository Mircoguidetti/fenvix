module w5(input logic clk, input logic [6:0] a, b, input logic [15:0] d, input logic [1:0] be, input logic we, output logic [15:0] q);
  logic [15:0] m [100]; logic [6:0] br; always_ff @(posedge clk) begin if (we && a < 100) begin if (be[0]) m[a][7:0] <= d[7:0]; if (be[1]) m[a][15:8] <= d[15:8]; end br <= b; end assign q = (we && a == br && be == 3) ? d : br < 100 ? m[br] : '0;
endmodule
