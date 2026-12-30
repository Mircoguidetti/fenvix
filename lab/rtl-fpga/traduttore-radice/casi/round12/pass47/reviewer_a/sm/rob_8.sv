module t(input clk, rst_n, input [7:0] av, input [7:0][31:0] apc, input [7:0] dv, input [7:0][2:0] did, input [7:0][63:0] dres, input flush, input [2:0] fid, output logic [3:0] cv, output logic [3:0][63:0] cres, output logic full);
typedef struct packed {logic v; logic done; logic [31:0] pc; logic [63:0] res;} e_t; e_t rob [8]; logic [2:0] head, tail; logic [3:0] cnt;
logic [3:0] n; logic [3:0] na;
always_comb begin n = 0; cv = 0; cres = '0; for (int i = 0; i < 4; i++) begin if (!(rob[(head + i) % 8].v && rob[(head + i) % 8].done)) break; cv[i] = 1; cres[i] = rob[(head + i) % 8].res; n = n + 1; end
 na = 0; for (int i = 0; i < 8; i++) if (av[i] && !full) na = na + 1; end
assign full = cnt > 8 - 8;
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin head <= 0; tail <= 0; cnt <= 0; for (int i = 0; i < 8; i++) rob[i] <= '0; end else begin
 automatic logic [2:0] p = tail;
 for (int i = 0; i < 8; i++) if (av[i] && !full) begin rob[p].v <= 1; rob[p].done <= 0; rob[p].pc <= apc[i]; p = p + 1; end
 for (int i = 0; i < 8; i++) if (dv[i]) begin rob[did[i]].done <= 1; rob[did[i]].res <= dres[i]; end
 for (int i = 0; i < 4; i++) if (cv[i]) rob[(head + i) % 8].v <= 0;
 if (flush) begin for (int i = 0; i < 8; i++) if (i > fid) rob[i].v <= 0; tail <= fid; cnt <= 0; end else begin tail <= p; cnt <= cnt + na - n; end head <= head + n; end
endmodule
