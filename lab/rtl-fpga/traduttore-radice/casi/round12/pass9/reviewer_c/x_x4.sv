module dec(input clk, input [63:0] s, input [7:0] a, output logic [7:0] q);
 always_ff @(posedge clk) unique casez (s) 64'b1?: q <= a; 64'b01??: q <= ~a; 64'b001??: q <= a + 1; endcase
endmodule
module x4(input clk, input [63:0] s, input [7:0] a, output [7:0] q, r); dec d(.*); dec e(clk, ~s, a, r); endmodule
