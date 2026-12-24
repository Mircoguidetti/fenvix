module e17_case_inside_param(input clk, input [6:0] op, output reg [2:0] q); localparam [6:0] LD = 7'b0000011, ST = 7'b0100011, AL = 7'b0110011; always @(posedge clk) case (op) LD: q <= 1; ST: q <= 2; AL, 7'b0010011: q <= 3; default: q <= 0; endcase
endmodule
