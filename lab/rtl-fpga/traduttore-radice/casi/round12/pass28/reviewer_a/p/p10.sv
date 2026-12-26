module p10(input [15:0] a, output logic [15:0] y);
 localparam logic [8:1] M = 8'b1000_0001; if (M[0] === 1'bx) assign y = 1; else assign y = 2;
endmodule
