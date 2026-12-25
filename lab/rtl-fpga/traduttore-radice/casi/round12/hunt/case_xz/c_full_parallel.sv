module c_full_parallel(input clk, input [1:0] a, input [3:0] d, output reg [3:0] o, output reg [3:0] p); always @* case (a) /*synthesis full_case parallel_case*/ 0: o = d; 1: o = ~d; 2: o = 0; endcase
 always @* (* full_case, parallel_case *) case (1'b1) a[0]: p = d; a[1]: p = 1; endcase endmodule
