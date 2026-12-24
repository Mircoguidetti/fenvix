module b07_case_z_item(input clk, input [1:0] a, output reg [2:0] q);
always @(posedge clk) case (a) 2'bzz: q <= 1; 2'b0z: q <= 2; 2'b10: q <= 3; default: q <= 4; endcase
endmodule
