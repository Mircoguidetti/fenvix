module t #(parameter W=4)(input clk, rst, hit, input [1:0] way, output logic [1:0] vic, output logic [W-1:0][1:0] age);
 always_ff @(posedge clk) if (rst) for (int i=0;i<W;i++) age[i] <= 2'(i); else if (hit) for (int i=0;i<W;i++) if (i == way) age[i] <= '0; else if (age[i] < age[way]) age[i] <= age[i] + 1'b1;
 always_comb begin vic = 'x; for (int i=0;i<W;i++) if (age[i] == W-1) vic = i; end
endmodule
