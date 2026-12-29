module t(input logic clk, clkb, rst, en, input logic [7:0] a, input logic [2:0] s, output logic [7:0] y, output logic [7:0] z);
logic [7:0] w [4:0]; assign w[0]=a^8'(s);
logic signed [2:0] q; always_ff @(posedge clk) begin q<=s; if (q>0) w[q] <= a; end assign y=w[2]; assign z=w[4];
endmodule
//C clk=2
