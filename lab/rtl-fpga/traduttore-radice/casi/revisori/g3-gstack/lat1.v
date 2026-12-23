module t(input clk, input [2:0] s, input a, input [3:0] x, output reg [3:0] y, output reg [3:0] z);
 reg [3:0] n;
 always @* begin (* full_case *) case (s) 3'd0: n = x; 3'd1: n = ~x; 3'd2: n = 4'd3; endcase end
 always @(posedge clk) begin y <= n; (* full_case *) case (s) 3'd0: z <= x; 3'd1: z <= ~x; endcase end
endmodule
