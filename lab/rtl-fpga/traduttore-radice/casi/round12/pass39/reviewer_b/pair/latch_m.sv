module t(input logic clk, clkb, rst, en, input logic [7:0] a, input logic [2:0] s, output logic [7:0] y, output logic [7:0] z);
logic [7:0] w [0:4]; assign w[0]=a^8'(s);
logic [7:0] l; always_latch if (w[1][0]) l = w[2]; always_ff @(posedge clk) begin w[1]<=w[0]; w[2]<=w[1]; w[3]<=l; w[4]<=w[3]; end assign y=w[3]; assign z=l;
endmodule
//C clk=2
