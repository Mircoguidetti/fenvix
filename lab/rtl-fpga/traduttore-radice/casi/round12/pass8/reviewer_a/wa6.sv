module wa6(input clk, input rst, input [7:0] a, output logic y);
 logic v [128]; always_ff @(posedge clk) begin for (int i=0;i<128;i++) if (rst) v[i] <= 0; else if (a[6:0] == 7'(i)) v[i] <= a[7]; end assign y = v[a[6:0]];
endmodule
