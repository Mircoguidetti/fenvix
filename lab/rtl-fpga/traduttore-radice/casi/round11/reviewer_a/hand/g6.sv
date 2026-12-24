//// vc1 
module vc1(input clk, input [1:0] d, output reg [3:0] q); localparam logic [3:0] T [4] = '{2,4,3,1}; reg [1:0] p = 2; wire w = T[p][0]; always @(posedge clk) p <= d; always @(posedge w) q <= q + 1; endmodule
//// vc2 
module vc2(input clk, input [1:0] d, output reg [3:0] q); localparam logic [3:0] T [4] = '{2,4,3,1}; reg [1:0] p = 2; always @(posedge clk) p <= d; always @(posedge T[p][0]) q <= q + 1; endmodule
//// vc3 
module vc3(input clk, input [1:0] d, output reg [3:0] q); reg [3:0] T [4] = '{2,4,3,1}; reg [1:0] p = 2; always @(posedge clk) p <= d; always @(posedge T[p][0]) q <= q + 1; endmodule
//// vc4 
module vc4(input clk, input [1:0] d, output reg [3:0] q); reg [3:0] T [4]; initial begin T[0]=2; T[1]=4; T[2]=3; T[3]=1; end reg [1:0] p = 2; always @(posedge clk) p <= d; always @(posedge T[p][0]) q <= q + 1; endmodule
//// vc5 
module vc5(input clk, input [1:0] d, output reg [3:0] q, output reg [3:0] z); localparam logic [3:0] T [4] = '{2,4,3,1}; reg [1:0] p; initial p = 2; always @(posedge clk) p <= d; always @(negedge T[p][0]) q <= q + 1; always @(posedge T[p][1] or negedge T[p][2]) z <= z + 3; endmodule
//// vc6 
module vc6(input clk, input [1:0] d, output reg [3:0] q); localparam logic [3:0] T [4] = '{2,4,3,1}; reg [1:0] p = 2; reg [3:0] l; always @(posedge clk) p <= d; always_latch if (T[p][0]) l = {2'b10,d}; always @(posedge l[3]) q <= q + 1; endmodule
//// vc7 
module vc7(input [1:0] p, input [1:0] d, output reg [3:0] q); localparam logic [3:0] T [4] = '{3,4,2,1}; always @(posedge T[p][0]) q <= q + 1; endmodule
//// vc8 
module vc8(input clk, input [1:0] p, input [1:0] d, output reg [3:0] q, output reg [3:0] c); localparam logic [3:0] T [4] = '{3,4,2,1}; always @(posedge T[p][0]) q <= q + 1; always @(posedge clk) c <= q + T[d]; endmodule
