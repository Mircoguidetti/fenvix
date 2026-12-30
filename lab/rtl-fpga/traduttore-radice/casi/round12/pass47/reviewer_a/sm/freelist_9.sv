module t(input clk, rst, input [3:0] rq, input [3:0] rel, input [3:0][3:0] rid, output logic [3:0] ok, output logic [3:0][3:0] id);
logic fr [9], nx [9];
always_comb begin for (int i = 0; i < 9; i++) nx[i] = fr[i]; ok = 0; id = 0; for (int a = 0; a < 4; a++) if (rq[a]) for (int i = 0; i < 9; i++) if (nx[i]) begin id[a] = 4'(i); ok[a] = 1; nx[i] = 0; break; end for (int a = 0; a < 4; a++) if (rel[a]) nx[rid[a]] = 1; end
always_ff @(posedge clk) for (int i = 0; i < 9; i++) fr[i] <= rst ? 1'b1 : nx[i];
endmodule
