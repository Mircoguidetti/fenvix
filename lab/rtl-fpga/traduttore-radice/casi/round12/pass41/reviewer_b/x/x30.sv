module x30(input logic clk, input logic [2:0] a, input logic [7:0] d, output logic [7:0] y); logic [7:0] r [8]; always_ff @(posedge clk) for (int i=0;i<8;i++) r[i] <= (a==i) ? d : (i==7 ? r[0] : r[i+1]); assign y = r[a] ^ r[~a];
endmodule
