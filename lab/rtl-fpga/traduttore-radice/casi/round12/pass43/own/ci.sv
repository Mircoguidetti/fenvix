module i1(input clk, input [15:0] x, output logic [15:0] q); logic [15:0] w; for (genvar i=0;i<4;i++) always_ff @(posedge clk) w[3'(i)*4+:4]<=x[i*4+:4]; assign q=w; endmodule
module i2(input clk, input [3:0][7:0] x, output logic [3:0][7:0] q); logic [7:0] w[4]; for (genvar i=0;i<4;i++) always_ff @(posedge clk) w[3'(i)]<=x[i]; assign q={w[3],w[2],w[1],w[0]}; endmodule
module i3(input clk, input [3:0][7:0] x, output logic [3:0][7:0] q); logic [7:0] w[4]; for (genvar i=0;i<4;i++) always_ff @(posedge clk) w[2'(unsigned'(i))]<=x[i]; assign q={w[3],w[2],w[1],w[0]}; endmodule
module i4(input clk, input [3:0][7:0] x, output logic [3:0][7:0] q); logic [7:0] w[4]; always_ff @(posedge clk) begin w[2'(3'd2)]<=x[0]; w[2'd3]<=x[1]; w[2'b01]<=x[2]; w[0]<=0; end assign q={w[3],w[2],w[1],w[0]}; endmodule
module i5(input clk, input [3:0][7:0] x, output logic [3:0][7:0] q); logic [7:0] w[4]; for (genvar i=0;i<4;i++) begin assign w[i]=x[i]; assign q[i]=w[2'(i)]; end endmodule
module i6(input clk, input [3:0] x, output logic [3:0] q); for (genvar i=0;i<4;i++) begin assign q[2'(i)]=x[i]; end endmodule
module i7(input clk, input [3:0][7:0] x, output logic [3:0][7:0] q); logic [7:0] w[4]; always_comb for (int i=0;i<4;i++) begin w[i]=x[i]; q[i]=w[2'(i)]; end endmodule
