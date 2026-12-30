// crossbar with rr arbiter, valid/ready, interfaces with modports
interface a05if #(parameter W=8) (input logic clk); logic v, r; logic [W-1:0] d; logic [1:0] dst; modport s(input v,d,dst, output r); modport m(output v,d,dst, input r); 
 function automatic logic fire(); return v & r; endfunction endinterface
module a05arb(input logic clk, rst, input logic [3:0] rq, input logic adv, output logic [3:0] g);
  logic [3:0] ptr; logic [7:0] dbl; assign dbl = {rq,rq} & ~({rq,rq} - {4'b0,ptr}); assign g = dbl[7:4] | dbl[3:0];
  always_ff @(posedge clk) if (rst) ptr <= 4'b1; else if (adv && |g) ptr <= {g[2:0],g[3]};
endmodule
module a05(input logic clk, rst, input logic [3:0] iv, output logic [3:0] ir, input logic [3:0][7:0] id, input logic [3:0][1:0] idst, output logic [3:0] ov, input logic [3:0] ora, output logic [3:0][7:0] od, output logic [15:0] cnt);
  a05if #(8) in[4](.clk); logic [3:0][3:0] rq, g;
  for (genvar i=0;i<4;i++) begin : gi assign in[i].v = iv[i]; assign in[i].d = id[i]; assign in[i].dst = idst[i]; assign ir[i] = in[i].r; 
    for (genvar o=0;o<4;o++) assign rq[o][i] = in[i].v && in[i].dst == 2'(o);
    always_comb begin in[i].r = 0; for (int o=0;o<4;o++) in[i].r |= g[o][i] & ora[o]; end end
  for (genvar o=0;o<4;o++) begin : go a05arb a(.clk,.rst,.rq(rq[o]),.adv(ora[o]),.g(g[o])); assign ov[o] = |rq[o];
    always_comb begin od[o] = '0; for (int i=0;i<4;i++) od[o] |= {8{g[o][i]}} & id[i]; end end
  logic [3:0] f; for (genvar i=0;i<4;i++) assign f[i] = in[i].fire();
  always_ff @(posedge clk) if (rst) cnt <= 0; else cnt <= cnt + 16'($countones(f));
endmodule
