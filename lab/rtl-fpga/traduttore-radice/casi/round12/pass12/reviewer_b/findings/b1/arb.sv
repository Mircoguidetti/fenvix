//T rr
//T rr2
//T wrr
//T prio
//T matrix
//T onehot
module rr #(N=5)(input logic clk, rst, input logic [N-1:0] req, output logic [N-1:0] gnt, output logic [$clog2(N)-1:0] idx, output logic any);
  logic [N-1:0] mask; wire [2*N-1:0] dbl = {req, req & mask}; wire [2*N-1:0] g = dbl & ~(dbl - 1);
  assign gnt = g[N-1:0] | g[2*N-1:N]; assign any = |req;
  always_comb begin idx = '0; for (int i=0;i<N;i++) if (gnt[i]) idx = i[$clog2(N)-1:0]; end
  always_ff @(posedge clk) if (rst) mask <= '1; else if (any) mask <= ~((gnt - 1) | gnt);
endmodule
module rr2 (input clk, rst_n, input [3:0] req, input ack, output reg [3:0] gnt);
  reg [1:0] last; integer i; reg found; reg [1:0] k;
  always @* begin gnt = 0; found = 0; k = 0; for (i = 1; i <= 4; i = i + 1) begin k = last + i; if (!found && req[k]) begin gnt[k] = 1; found = 1; end end end
  always @(posedge clk or negedge rst_n) if (!rst_n) last <= 3; else if (ack) case (1'b1) gnt[0]: last <= 0; gnt[1]: last <= 1; gnt[2]: last <= 2; gnt[3]: last <= 3; endcase
endmodule
module wrr #(N=4, W=3)(input logic clk, rst, input logic [N-1:0] req, input logic [N-1:0][W-1:0] weight, output logic [N-1:0] gnt);
  logic [N-1:0][W-1:0] cred; logic [N-1:0] elig; logic [$clog2(N)-1:0] cur;
  for (genvar i=0;i<N;i++) begin : g assign elig[i] = req[i] && cred[i] != 0; end
  always_comb begin automatic logic [N-1:0] r = |elig ? elig : req; gnt = '0;
    for (int unsigned i=0;i<N;i++) begin automatic int unsigned j = (int'(cur) + i) % N; if (r[j]) begin gnt[j] = 1'b1; break; end end end
  always_ff @(posedge clk) if (rst) begin cred <= weight; cur <= 0; end else begin
    if (~|elig) cred <= weight; else for (int i=0;i<N;i++) if (gnt[i]) cred[i] <= cred[i] - 1'b1;
    foreach (gnt[i]) if (gnt[i]) cur <= 2'(i+1);
  end
endmodule
module prio (input [15:0] r, input [15:0] m, output reg [3:0] a, output reg v, output [4:0] lz, output [4:0] pc);
  always @* begin casez (r & m) 16'b???????????????1: {v,a}=5'h10; 16'b??????????????10: {v,a}=5'h11; 16'b?????????????100: {v,a}=5'h12; 16'b????????????1000: {v,a}=5'h13; default: begin v = |(r&m); a = 0; for (int i=15;i>=4;i--) if (r[i]&m[i]) a = i; end endcase end
  function automatic [4:0] clz(input [15:0] x); integer i; begin clz = 16; for (i=0;i<16;i=i+1) if (x[i]) clz = 15 - i; end endfunction
  function automatic [4:0] pop(input [15:0] x); if (x == 0) return 0; pop = 0; while (x != 0) begin pop += x[0]; x >>= 1; end endfunction
  assign lz = clz(r); assign pc = $countones(r ^ m);
endmodule
module matrix #(N=4)(input logic clk, rst, input logic [N-1:0] req, output logic [N-1:0] gnt);
  logic [N-1:0] m [N];
  always_comb for (int i=0;i<N;i++) begin gnt[i] = req[i]; for (int j=0;j<N;j++) if (j != i && req[j] && m[j][i]) gnt[i] = 1'b0; end
  always_ff @(posedge clk) if (rst) for (int i=0;i<N;i++) for (int j=0;j<N;j++) m[i][j] <= i < j; else
    for (int i=0;i<N;i++) if (gnt[i]) begin m[i] <= '0; for (int j=0;j<N;j++) if (j!=i) m[j][i] <= 1'b1; end
endmodule
module onehot (input logic [7:0] s, input logic [7:0][7:0] d, output logic [7:0] q, output logic e, output logic [2:0] b);
  always_comb begin q = '0; for (int i=0;i<8;i++) q |= {8{s[i]}} & d[i]; end
  assign e = !$onehot0(s); assign b = {|s[7:4], |{s[7:6],s[3:2]}, |{s[7],s[5],s[3],s[1]}};
endmodule
