module wa5(input clk, input rst, input [7:0] a, output logic [127:0] v, output logic [6:0] c);
 always_ff @(posedge clk) begin for (int i=0;i<128;i++) if (rst) v[i] <= 0; else if (a[6:0] == 7'(i)) v[i] <= a[7]; if (v == 0) c <= c + 1; end
endmodule
