module a14_case_x_item(input clk, input [1:0] a, output reg [3:0] q, output reg z);
always @(posedge clk) begin case (a) 2'b0x: q <= 1; 2'b1x: q <= 2; 2'b10: q <= 3; default: q <= 4; endcase z <= (a[0] === 1'bx); end
endmodule
