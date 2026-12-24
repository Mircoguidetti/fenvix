//// pa1 
module pa1(input clk, input [1:0] k, input we, input [7:0] a, output [7:0] o); localparam logic [7:0] T [4] = '{8'h1, 8'h22, 8'h33, 8'hf4}; reg [7:0] m [4] = T; always @(posedge clk) if (we) m[k] <= a; assign o = m[k]; endmodule
//// pa2 
module pa2(input clk, input [1:0] k, input we, input [7:0] a, output [7:0] o); localparam logic [7:0] T [4] = '{8'h1, 8'h22, 8'h33, 8'hf4}; reg [7:0] m [4]; initial m = T; always @(posedge clk) if (we) m[k] <= a; assign o = m[k]; endmodule
//// pa3 
module pa3(input clk, input [1:0] k, input we, input [7:0] a, output [7:0] o); reg [7:0] m [4] = '{8'h1, 8'h22, 8'h33, 8'hf4}; always @(posedge clk) if (we) m[k] <= a; assign o = m[k]; endmodule
//// pa4 
module pa4(input clk, input [1:0] k, input we, input [7:0] a, output [7:0] o); localparam logic [7:0] T [4] = '{8'h1, 8'h22, 8'h33, 8'hf4}; reg [7:0] m [4]; integer i; initial for (i=0;i<4;i=i+1) m[i] = T[i]; always @(posedge clk) if (we) m[k] <= a; assign o = m[k]; endmodule
//// pa5 
module pa5(input clk, input [1:0] k, input rst, we, input [7:0] a, output [7:0] o); localparam logic [7:0] T [4] = '{8'h1, 8'h22, 8'h33, 8'hf4}; reg [7:0] m [4]; always @(posedge clk) if (rst) m <= T; else if (we) m[k] <= a; assign o = m[k]; endmodule
//// pa6 
module pa6(input clk, input [1:0] k, input rst, we, input [7:0] a, output [7:0] o); localparam logic [7:0] T [4] = '{8'h1, 8'h22, 8'h33, 8'hf4}; wire [7:0] w [4]; assign w = T; reg [7:0] m; always @(posedge clk) if (we) m <= a; assign o = w[k] ^ m; endmodule
//// pa7 
module pa7(input clk, input [1:0] k, input rst, we, input [7:0] a, output [7:0] o); localparam logic [7:0] T [4] = '{8'h1, 8'h22, 8'h33, 8'hf4}; reg [7:0] w [4]; initial w = T; reg [7:0] m; always @(posedge clk) if (we) m <= a; assign o = w[k] ^ m; endmodule
//// pa8 
module pa8_sub #(parameter logic [7:0] T [4] = '{0,0,0,0}) (input clk, input [1:0] k, input we, input [7:0] a, output [7:0] o); reg [7:0] m [4] = T; always @(posedge clk) if (we) m[k] <= a; assign o = m[k]; endmodule
module pa8(input clk, input [1:0] k, input we, input [7:0] a, output [7:0] o); pa8_sub #(.T('{8'h1, 8'h22, 8'h33, 8'hf4})) u (.*); endmodule
//// pa9 
module pa9(input clk, input [1:0] k, input rst, we, input [7:0] a, output [7:0] o); localparam logic [7:0] T [4] = '{8'h1, 8'h22, 8'h33, 8'hf4}; reg [7:0] m [4]; always_comb begin m = T; if (we) m[k] = a; end assign o = m[k] ^ m[~k]; endmodule
//// pa10 
module pa10(input clk, input [1:0] k, input we, input [7:0] a, output [7:0] o); localparam logic [3:0][7:0] T = {8'h1, 8'h22, 8'h33, 8'hf4}; reg [3:0][7:0] m = T; always @(posedge clk) if (we) m[k] <= a; assign o = m[k]; endmodule
//// pa11 
module pa11(input clk, input [1:0] k, input we, input [7:0] a, output [7:0] o); const logic [7:0] T [4] = '{8'h1, 8'h22, 8'h33, 8'hf4}; reg [7:0] m [4] = T; always @(posedge clk) if (we) m[k] <= a; assign o = m[k]; endmodule
//// pa12 
module pa12(input clk, input [1:0] k, input we, input [7:0] a, output [7:0] o); reg [7:0] n [4] = '{8'h1, 8'h22, 8'h33, 8'hf4}; reg [7:0] m [4]; initial m = n; always @(posedge clk) if (we) m[k] <= a; assign o = m[k]; endmodule
