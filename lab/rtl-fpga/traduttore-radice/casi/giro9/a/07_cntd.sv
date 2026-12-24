// @ cntd - clk=2
module cntd(input logic clk, input logic rst_n, input logic push, input logic pop, input logic [1:0] pid, input logic [1:0] qid, output logic [3:0] full);
logic [3:0] cnt_q [0:3], cnt_d [0:3];
always_comb begin
  for (int i = 0; i < 4; i++) cnt_d[i] = cnt_q[i];
  if (push) cnt_d[pid] = cnt_d[pid] + 1;
  if (pop)  cnt_d[qid] = cnt_d[qid] - 1;
end
always_ff @(posedge clk or negedge rst_n) if (!rst_n) for (int i = 0; i < 4; i++) cnt_q[i] <= 0; else for (int i = 0; i < 4; i++) cnt_q[i] <= cnt_d[i];
always_comb for (int i = 0; i < 4; i++) full[i] = cnt_q[i] == 15;
endmodule
