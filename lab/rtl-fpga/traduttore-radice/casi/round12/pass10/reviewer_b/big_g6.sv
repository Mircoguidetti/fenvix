module g6(input clk, rst, input [255:0] d, input v, output logic [255:0] q, output logic [57:0] s); // scrambler 256 bit for clock x^58+x^39+1
 always_ff @(posedge clk) if (rst) s<='1; else if (v) begin automatic logic [57:0] t = s; for (int i=0;i<256;i++) begin automatic logic b = d[i]^t[57]^t[38]; q[i]<=b; t={t[56:0],b}; end s<=t; end endmodule
