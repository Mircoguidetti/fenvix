module r1024(input clk, rst, input we, inv, input [$clog2(1024)-1:0] wa, ra, input [7:0] m, output logic v, output logic [1024-1:0] valid);
 always_ff @(posedge clk) if (rst) valid <= '0; else for (int i = 0; i < 1024; i++) if (we && wa == i) valid[i] <= 1'b1; else if (inv && m == i[7:0]) valid[i] <= 1'b0;
 always_ff @(posedge clk) v <= valid[ra];
endmodule
