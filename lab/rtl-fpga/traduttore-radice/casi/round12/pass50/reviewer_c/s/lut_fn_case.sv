
module lut_fn_case (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
function automatic logic [3:0] sb(input logic [3:0] x); case (x) 0: sb = 12; 1: sb = 5; 2: sb = 6; 3: sb = 11; 4: sb = 9; 5: sb = 0; 6: sb = 10; 7: sb = 13; 8: sb = 3; 9: sb = 14; 10: sb = 15; 11: sb = 8; 12: sb = 4; 13: sb = 7; 14: sb = 1; 15: sb = 2; endcase endfunction always_comb for (int i = 0; i < 4; i++) y[4*i +: 4] = sb(d[4*i +: 4] ^ e[3:0]);
endmodule
