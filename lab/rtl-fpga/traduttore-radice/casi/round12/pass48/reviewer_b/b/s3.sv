// crossbar with rr arbiters in packed arrays of struct, decoupled
module rr #(int N=4)(input logic clk, rst, input logic [N-1:0] req, input logic ack, output logic [N-1:0] gnt);
  logic [N-1:0] mask; logic [2*N-1:0] dbl, g2;
  always_comb begin dbl = {req, req & mask}; g2 = dbl & (~dbl + 1'b1); gnt = g2[N-1:0] | g2[2*N-1:N]; end
  always_ff @(posedge clk) if (rst) mask <= '1; else if (ack && |gnt) mask <= ~((gnt - 1'b1) | gnt);
endmodule
module t(input logic clk, rst, input logic [3:0] iv, input logic [3:0][9:0] id, output logic [3:0] ir, output logic [3:0] ov, output logic [3:0][7:0] od, input logic [3:0] ordy);
  typedef struct packed {logic [1:0] dst; logic [7:0] d;} f_t; f_t [3:0] f; assign f = id; logic [3:0][3:0] rq, gt;
  for (genvar o=0;o<4;o++) begin : x
    for (genvar i=0;i<4;i++) assign rq[o][i] = iv[i] && f[i].dst == o;
    logic nx; assign nx = !ov[o] || ordy[o]; rr u(.clk, .rst, .req(rq[o]), .ack(nx), .gnt(gt[o]));
    always_ff @(posedge clk) if (rst) ov[o] <= 1'b0; else if (nx) begin ov[o] <= |rq[o]; for (int i=0;i<4;i++) if (gt[o][i]) od[o] <= f[i].d; end
  end
  always_comb begin ir = '0; for (int i=0;i<4;i++) for (int o=0;o<4;o++) ir[i] |= gt[o][i] & (~ov[o] | ordy[o]); end
endmodule
