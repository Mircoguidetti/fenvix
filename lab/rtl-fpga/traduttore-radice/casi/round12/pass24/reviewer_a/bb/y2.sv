module y2(input clk, input [7:0] d, input [2:0] i, output logic [7:0] o, output e1); 
logic [7:0] m [8]; initial begin for (int k = 0; k < 8; k++) m[k] = f(k); end function automatic logic [7:0] f(input int k); f = 1; repeat (k) f = f * 3; endfunction always_ff @(posedge clk) o <= m[i] ^ d; localparam logic [7:0] K = f(3); assign e1 = K != 27; endmodule
