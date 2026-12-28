module s(input clk, output logic [7:0] q); initial q=8'h5a; always_ff @(posedge clk) q<=q+1; endmodule
module k9(input clk, input [7:0] a, output logic [7:0] y); logic [7:0] m[0:1]='{default:0}; s u(clk,m[0]); s v(clk,m[1]); logic [7:0] r; initial r=m[0]; always_ff @(posedge clk) begin r<=r+a; y<=r+m[1]; end endmodule
