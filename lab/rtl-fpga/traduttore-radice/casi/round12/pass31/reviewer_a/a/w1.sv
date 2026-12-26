interface bus_if #(parameter int AW = 8, DW = 32)(input logic clk); logic [AW-1:0] adr; logic [DW-1:0] wdat, rdat; logic we, req, ack; modport m(output adr, wdat, we, req, input rdat, ack, clk); modport s(input adr, wdat, we, req, clk, output rdat, ack); endinterface
module slv #(parameter logic [7:0] BASE = 0, parameter int N = 4)(bus_if.s b, input rst_n, output logic [31:0] regs [N], output logic sel);
  assign sel = b.req && (b.adr & 8'hf0) == BASE; wire [$clog2(N)-1:0] ix = b.adr[2 +: $clog2(N)];
  always_ff @(posedge b.clk or negedge rst_n) if (!rst_n) begin foreach (regs[i]) regs[i] <= 32'(i); b.ack <= 0; end else begin b.ack <= sel && !b.ack; if (sel && b.we && ix < N) regs[ix] <= b.wdat; end
  always_comb b.rdat = sel ? regs[ix] : '0;
endmodule
module t(input clk, rst_n, input [7:0] adr, input [31:0] wd, input we, rq, input who, output logic [31:0] rd [2], output logic [1:0] ak, output logic [31:0] x);
  bus_if b [2] (.clk(clk)); logic [31:0] r0 [4], r1 [3]; logic [1:0] s;
  assign b[0].adr = adr; assign b[1].adr = adr + 8'd4; assign b[0].wdat = wd; assign b[1].wdat = ~wd; assign b[0].we = we & who; assign b[1].we = we & ~who; assign b[0].req = rq; assign b[1].req = rq;
  slv #(8'h10) u0(b[0], rst_n, r0, s[0]); slv #(8'h20, 3) u1(b[1], rst_n, r1, s[1]);
  assign rd[0] = b[0].rdat; assign rd[1] = b[1].rdat; assign ak = {b[1].ack, b[0].ack}; always_comb begin x = 0; foreach (r0[i]) x ^= r0[i]; foreach (r1[i]) x += r1[i]; end
endmodule
