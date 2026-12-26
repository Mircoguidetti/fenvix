//C clk=2
module fc(input clk, input [1:0] s, input [3:0] h, input [7:0] a, output reg [7:0] y, z, output reg [1:0] w); always @* case (s) // synopsys full_case parallel_case
 0: y = a; 1: y = ~a; 2: y = 3; endcase
 always @(posedge clk) (* parallel_case, full_case *) case (1'b1) h[0]: z <= a; h[1]: z <= 1; h[2]: z <= 2; endcase
 always @* begin w = 0; case (h) /* synthesis full_case */ 1: w = 1; 2: w = 2; endcase end endmodule
