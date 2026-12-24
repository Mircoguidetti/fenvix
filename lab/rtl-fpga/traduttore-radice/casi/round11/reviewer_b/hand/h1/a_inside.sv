//C clk=2
module a_inside(input clk, input [7:0] d, input [3:0] lo, output reg a, output reg b, output reg [2:0] c);
 always @(posedge clk) begin a <= d inside {8'd3, [8'd10:8'd20], 8'b1?0?_0011}; b <= d ==? 8'b1x0x_1??1; casez (d) 8'b1???????: c <= 1; 8'b01??????: c <= 2; 8'b001?????: c <= 3; default: c <= 0; endcase end
endmodule
