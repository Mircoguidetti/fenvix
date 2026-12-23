module sb(input clk, input a, output reg [15:0] q); parameter string S = "xyz"; parameter logic [23:0] V = "abc"; parameter V2 = "de";
typedef enum logic [1:0] {A, B = 2} en; localparam en EN = B; localparam en EE [0:1] = '{A, B}; localparam shortreal SR = 1.5; localparam real RR = 2; 
localparam string N = "";
localparam type TY = logic [3:0]; localparam TY T4 = 5; localparam bit [1:0][3:0] BB = '{4'd3, 4'd5};
always @(posedge clk) q <= a; endmodule
