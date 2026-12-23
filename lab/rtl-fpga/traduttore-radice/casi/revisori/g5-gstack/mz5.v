module q(input clk, input rst, input we, input [9:0] a, input [9:0] b, input [31:0] d, output reg [31:0] y);
(* ram_style = "block" *) reg [31:0] m [1023:0]; reg [9:0] rb;
always @(posedge clk) begin if (we) m[a] <= d; rb <= b; end
always @* y = m[rb];
endmodule
