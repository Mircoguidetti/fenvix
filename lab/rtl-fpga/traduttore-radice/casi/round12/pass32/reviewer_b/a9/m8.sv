module s(input [7:0] c, output logic [7:0] q); assign q=c+1; endmodule
module m8(input clk, output logic [7:0] r0); logic [7:0] m[4]='{default:8'h0}; for(genvar i=1;i<4;i++) begin: g s u(m[i-1],m[i]); end initial r0=m[3]; always_ff @(posedge clk) r0<=r0+m[1]; endmodule
