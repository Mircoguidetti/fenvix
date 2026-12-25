module xe(input clk, input en, input rst_n, input [31:0] a, input [7:0] d, output logic [7:0] o);
 always_comb begin o = d; unique casez (a[3:0]) 4'b1zzz: o = 1; 4'b01??: o = 2; endcase end
endmodule
