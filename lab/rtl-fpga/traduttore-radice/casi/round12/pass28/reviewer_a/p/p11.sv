module p11(input [15:0] a, output logic [15:0] y);
 localparam logic [8:1] M = 8'b1000_0001; case (M[0]) 0: assign y = 1; 1: assign y = 2; default: assign y = 3; endcase
endmodule
