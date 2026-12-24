//// ra 
module ra(input clk, input [1:0] a0, a3, input [7:0] d0,d1, input [7:0] en, output [31:0] q); reg [7:0] m0 [0:3]; reg [1:0] r2; reg [7:0] r1;
always @(posedge clk) begin if (en[2]) m0[r2] <= r1 + d1; end
always @(posedge clk) begin if (en[3]) m0[a0] <= d0; r1 <= m0[a3]; end 
always @(posedge clk) r2 <= d1; assign q = {m0[0],m0[1],m0[2],m0[3]}; endmodule
//// rb 
module rb(input clk, input [1:0] a0, a3, input [7:0] d0,d1, input [7:0] en, output [31:0] q); reg [7:0] m0 [0:3]; reg [1:0] r2; reg [7:0] r1;
always @(posedge clk) begin if (en[2]) m0[a0] <= d1; end
always @(posedge clk) begin r2 <= d1; if (en[3]) m0[a3] <= m0[a0]; end 
assign q = {m0[0],m0[1],m0[2],m0[3]}; endmodule
//// rc 
module rc(input clk, input [1:0] a0, a3, input [7:0] d0,d1, input [7:0] en, output [31:0] q); reg [7:0] m0 [0:3]; reg [1:0] r2; reg [7:0] r1; integer i0;
always @(posedge clk) begin for (i0=0; i0<=3; i0=i0+1) if (a3 == i0) m0[i0] <= d1; end
always @(posedge clk) begin r2 <= d1; if (en[3]) m0[a0] <= d0; end 
assign q = {m0[0],m0[1],m0[2],m0[3]}; endmodule
//// rd 
module rd(input clk, input [1:0] a0, a3, input [7:0] d0,d1, input [7:0] en, output [31:0] q); reg [7:0] m0 [0:3]; reg [1:0] r2; reg [7:0] r1; integer i0, i1;
always @(posedge clk) begin for (i0=0; i0<=3; i0=i0+1) if (a3 == i0) m0[i0] <= d1; end
always @(posedge clk) begin r2 <= d1; if (en[3]) for (i1=0; i1<3; i1=i1+1) m0[i1] <= m0[i1+1]; end 
assign q = {m0[0],m0[1],m0[2],m0[3]}; endmodule
//// re 
module re(input clk, input [1:0] a0, a3, input [7:0] d0,d1, input [7:0] en, output [31:0] q); reg [7:0] m0 [0:3]; reg [1:0] r2; reg [7:0] r1; integer i0, i1;
always @(posedge clk) begin r1 <= d0; if (en[0]) m0[r2] <= d1; end
always @(posedge clk) begin r2 <= r1; if (en[3]) m0[a3] <= d0; end 
assign q = {m0[0],m0[1],m0[2],m0[3]}; endmodule
//// rf 
module rf(input clk, input rst, input [1:0] a0, a3, input [7:0] d0,d1, input [7:0] en, output [31:0] q); reg [7:0] m0 [0:3]; reg [1:0] r2; reg [7:0] r1; integer i0, i1;
always @(posedge clk) begin if (en[0]) m0[a0] <= d1; end
always @(posedge clk or posedge rst) if (rst) r1 <= 0; else begin r1 <= d0; if (en[3]) m0[a3] <= d0; end 
assign q = {m0[0],m0[1],m0[2],m0[3]}; endmodule
