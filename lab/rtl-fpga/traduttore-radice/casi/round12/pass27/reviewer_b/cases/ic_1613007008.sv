//C clk=4@0,ck=4@1 rst
module H2 #(parameter int S = 1)(input ck, input rn, input [7:0] d, output [7:0] q);
  logic [7:0] st; logic [7:0] mem [0:3]; logic hold; logic [7:0] cfg = 8'h11;
  always_ff @(negedge ck or negedge rn) if (!rn) st <= S; else begin st <= st + d; mem[st[1:0]] <= d; end
  always_latch if (!ck) hold = d[0];
  if (S > 1) begin : bg logic [7:0] x; always_comb x = st ^ mem[1]; assign q = x + {7'd0, hold}; end
  else begin : sm wire [7:0] x = ~st; assign q = x; end
endmodule
module K3 #(parameter N = 3)(input ck, input rn, output logic g); logic [1:0] n; always_ff @(posedge ck or negedge rn) if (!rn) begin n <= 0; g <= 0; end else if (n == N - 1) begin n <= 0; g <= ~g; end else n <= n + 1; endmodule
module H4 #(parameter int S = 1)(input ck, input rn, input [7:0] d, output [7:0] q);
  logic [7:0] st; logic [7:0] mem [0:3]; logic hold; logic [7:0] cfg = 8'h11;
  always_ff @(negedge ck or negedge rn) if (!rn) st <= S; else begin st <= st + d; mem[st[1:0]] = d; end
  always_ff @(negedge ck) hold <= d[1];
  if (S > 1) begin : bg logic [7:0] x; always_comb x = st ^ mem[1]; assign q = x + {7'd0, hold}; end
  else begin : sm wire [7:0] x = ~st; assign q = x; end
endmodule
module K5 #(parameter N = 3)(input ck, input rn, output logic g); logic [1:0] n; always_ff @(posedge ck or negedge rn) if (!rn) begin n <= 0; g <= 0; end else if (n == N - 1) begin n <= 0; g <= ~g; end else n <= n + 1; endmodule
module case_1613007008(input clk, input ck, input rst, input en, input f, input [7:0] a, input [7:0] b, output [175:0] o, output [4:0] p); wire rst_n = ~rst;
logic [0:3][7:0] g1_q;
for (genvar g = 0; g < 4; g++) begin : g1 logic [7:0] t; if (g[0] == 1) begin : e always_ff @(posedge ck or negedge rst_n) if (!rst_n) g1_q[g] <= 8'(g * 7); else if (en) g1_q[g] <= (g > 0 ? g1_q[(g + 3) % 4] : (b & a)) + t; end
  else begin : o always_ff @(negedge clk) g1_q[g] <= (g > 0 ? g1_q[(g + 3) % 4] : (b & a)) ^ t; end
  always_comb t = b + 8'(g); end
wire [7:0] w0_ = g1[3].t;
wire [7:0] h2_q0, h2_q1; H2 #(2) h20(.ck(ck), .rn(rst_n), .d(w0_), .q(h2_q0)); H2 #(1) h21(.ck(ck), .rn(rst_n), .d(a), .q(h2_q1));
always_ff @(posedge clk) if (f) h21.cfg <= h20.cfg + h21.st;
wire [7:0] w1_ = h20.mem[3];
wire k3; K3 #(1) k3_i(.ck(ck), .rn(rst_n), .g(k3));
wire [7:0] w2_ = w1_;
logic [7:0] u23; wire us3 = h20.mem[3][5]; always @(posedge k3 or posedge us3 or negedge rst_n) if (us3) u23 <= w1_; else if (!rst_n) u23 <= 8'd45; else u23 <= (g1_q[1] + h2_q1);
wire [7:0] w3_ = u23;
wire [7:0] h4_q0, h4_q1; H4 #(3) h40(.ck(k3), .rn(rst_n), .d(g1_q[0]), .q(h4_q0)); H4 #(2) h41(.ck(k3), .rn(rst_n), .d(g1_q[1]), .q(h4_q1));
always_ff @(posedge ck) if (k3) h40.cfg <= h40.mem[1];
always_ff @(posedge ck) if (k3) h41.cfg = h40.cfg + h41.st;
wire [7:0] w4_ = h40.mem[1];
logic [1:0] op5, on5; always_ff @(posedge k3 or negedge rst_n) if (!rst_n) op5 <= 0; else op5 <= op5 == 2 ? 0 : op5 + 1; always_ff @(negedge k3 or negedge rst_n) if (!rst_n) on5 <= 0; else on5 <= op5; wire oc5 = (op5 == 2) | (on5 == 2); logic [7:0] oq5; always_ff @(posedge oc5) oq5 <= oq5 + (g1_q[1] + h4_q1);
wire [7:0] w5_ = oq5;
wire k5; K5 #(3) k5_i(.ck(ck), .rn(rst_n), .g(k5));
logic [7:0] q6; always_ff @(negedge ck or negedge rst_n) if (!rst_n) q6 <= 8'd19; else q6 <= q6;
assign o = {g1_q[0], g1_q[1], g1_q[2], g1_q[3], g1[3].t, w0_, h2_q0, h2_q1, h20.st, h21.sm.x, h20.mem[3], w1_, w2_, w3_, h4_q0, h4_q1, h40.st, h41.bg.x, h40.mem[1], w4_, w5_, q6}; assign p = {1'b0, h21.hold, k3, h41.hold, k5};
endmodule
