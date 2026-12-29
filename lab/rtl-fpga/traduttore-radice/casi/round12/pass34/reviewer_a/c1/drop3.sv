module t(input clk, input [7:0] d, input [2:0] i, output logic [7:0] y, output logic z);
 localparam bit P = 1'b0;
 always_comb begin z = P && d[i+8]; y = d; if (P || i[0]) y[i +: 3] = 3'd5; end
endmodule
