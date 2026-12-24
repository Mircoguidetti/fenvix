//// qa1 
module qa1(input clk, input we, input [7:0] a, output reg [7:0] r); localparam logic [7:0] T [4] = '{8'h1, 8'h22, 8'h33, 8'hf4}; initial r = T[2]; always @(posedge clk) if (we) r <= a; endmodule
//// qa2 
module qa2(input clk, input we, input [7:0] a, output [7:0] o); localparam logic [7:0] T [4] = '{8'h1, 8'h22, 8'h33, 8'hf4}; reg [7:0] r = T[2]; always @(posedge clk) if (we) r <= a; assign o = r; endmodule
//// qa3 
module qa3(input clk, input we, input [7:0] a, output [7:0] o); localparam logic [7:0] T [4] = '{8'h1, 8'h22, 8'h33, 8'hf4}; reg [7:0] r; always @(posedge clk) if (we) r <= r + T[a[1:0]]; else r <= T[3]; assign o = r; initial r = T[0] + T[1]; endmodule
//// qa4 
module qa4(input clk, input rst, input [2:0] a, output reg [15:0] o); parameter N = 8; function automatic logic [15:0] gen(input int i); return 16'(i * i + 3); endfunction reg [15:0] rom [0:N-1]; initial for (int i = 0; i < N; i++) rom[i] = gen(i); always @(posedge clk) o <= rom[a]; endmodule
//// qa5 
module qa5(input clk, input rst, input [2:0] a, output reg [15:0] o); parameter N = 8; typedef logic [15:0] tab_t [0:N-1]; function automatic tab_t gen(); for (int i = 0; i < N; i++) gen[i] = 16'(i * i + 3); endfunction localparam tab_t T = gen(); always @(posedge clk) o <= T[a]; endmodule
//// qa6 
module qa6(input clk, input [1:0] a, output reg [7:0] o); localparam logic [7:0] T [4] = '{8'h1, 8'h22, 8'h33, 8'hf4}; reg [7:0] rom [0:3]; initial begin rom[0] = T[3]; rom[1] = T[2]; rom[2] = T[1]; rom[3] = T[0]; end always @(posedge clk) o <= rom[a]; endmodule
//// qa7 
module qa7(input clk, input [1:0] a, output reg [7:0] o); localparam logic [31:0] T = 32'h01223344; reg [7:0] rom [0:3]; integer i; initial for (i=0;i<4;i=i+1) rom[i] = T[8*i +: 8]; always @(posedge clk) o <= rom[a]; endmodule
//// qa8 
module qa8_s #(parameter [7:0] V = 0) (input clk, input we, input [7:0] a, output reg [7:0] o); initial o = V; always @(posedge clk) if (we) o <= a; endmodule
module qa8(input clk, input [3:0] we, input [7:0] a, output [31:0] o); localparam logic [7:0] T [4] = '{8'h1, 8'h22, 8'h33, 8'hf4}; genvar g; generate for (g=0; g<4; g=g+1) begin : l qa8_s #(.V(T[g])) u(clk, we[g], a, o[8*g+:8]); end endgenerate endmodule
//// qa9 
module qa9(input clk, input we, input [7:0] a, output [7:0] o); localparam logic [3:0][7:0] T = {8'h1, 8'h22, 8'h33, 8'hf4}; reg [7:0] r = T[2]; always @(posedge clk) if (we) r <= a; assign o = r; endmodule
//// qa10 
module qa10(input clk, input we, input [7:0] a, output [7:0] o); typedef struct packed {logic [3:0] a; logic [3:0] b;} s_t; localparam s_t C [2] = '{'{a:3,b:4}, '{a:5,b:6}}; s_t r = C[1]; always @(posedge clk) if (we) r <= a; assign o = r; endmodule
//// qa11 
module qa11(input clk, input we, input [7:0] a, output [7:0] o); localparam logic [7:0] T [2][2] = '{'{8'h1, 8'h22}, '{8'h33, 8'hf4}}; reg [7:0] r; int i; initial begin i = 1; r = T[i][0]; r = r ^ T[0][i]; end always @(posedge clk) if (we) r <= a; assign o = r; endmodule
