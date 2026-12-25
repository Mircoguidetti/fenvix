module ii10_s(input [7:0] i, output [7:0] o); assign o = i ^ 8'h5a; endmodule
module ii10(input clk, input [7:0] a, output logic [7:0] y, z); logic [7:0] x; wire [7:0] n; ii10_s s(x, n); integer k; always @(posedge clk) begin for (k=0;k<8;k=k+1) y[k] = n[7-k]; x = x + a; end assign z = x; endmodule
