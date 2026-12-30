module uq(input clk, input [2:0] sel, input [2:0] s2, input [7:0] a, b, c, output reg [7:0] y, z, w, v);
 always @* begin y = 0; unique case (1'b1) sel[0]: y = a; sel[1]: y = b; sel[2]: y = c; endcase end
 always @* begin z = 8'h7; unique casez (sel) 3'b??1: z = a; 3'b?1?: z = b; 3'b1??: z = c; default: ; endcase end
 always @* begin w = 8'h7; priority case (1'b1) sel[0]: w = a; sel[1]: w = b; sel[2]: w = c; endcase end
 always @(posedge clk) unique0 case (s2) sel: v <= a; 3'd2: v <= b; 3'd5, 3'd2: v <= c; endcase
endmodule
module uq2(input clk, input [2:0] sel, input [2:0] s2, input [7:0] a, b, c, output reg [7:0] y, output reg [2:0] g);
 always @(posedge clk) begin (* full_case, parallel_case *) case (1'b1) sel[0]: y <= a; sel[1]: y <= b; sel[2]: y <= c; endcase case (s2) // synopsys parallel_case
  a[2:0]: g <= 1; b[2:0]: g <= 2; default: g <= 0; endcase end
endmodule
