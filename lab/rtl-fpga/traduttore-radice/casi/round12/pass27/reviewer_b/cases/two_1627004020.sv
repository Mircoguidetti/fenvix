//C clk=4@0 rst_n
module H3 #(parameter int S = 1)(input ck, input rn, input [7:0] d, output [7:0] q);
  logic [7:0] st; logic [7:0] mem [0:3]; logic hold; logic [7:0] cfg = 8'h11;
  always_ff @(negedge ck) if (!rn) st <= S; else begin st <= d ^ cfg;  end
  always_latch if (!ck) hold = d[0];
  if (S > 1) begin : bg logic [7:0] x; always_comb x = st ^ mem[1]; assign q = x + {7'd0, hold}; end
  else begin : sm wire [7:0] x = ~st; assign q = x; end
endmodule
module H4 #(parameter int S = 1)(input ck, input rn, input [7:0] d, output [7:0] q);
  logic [7:0] st; logic [7:0] mem [0:3]; logic hold; logic [7:0] cfg;
  always_ff @(negedge ck) if (!rn) st <= S; else begin st <= mem[d[1:0]] + 1; mem[S & 3] <= st; end
  always_ff @(negedge ck) hold <= d[1];
  if (S > 1) begin : bg logic [7:0] x; always_comb x = st ^ mem[1]; assign q = x + {7'd0, hold}; end
  else begin : sm wire [7:0] x = ~st; assign q = x; end
endmodule
module case_1627004020(input clk, input rst_n, input en, input f, input [7:0] a, input [7:0] b, output [111:0] o, output [2:0] p);
logic [7:0] f1_n, f1_h, f1_o; logic [7:0] f1_v [0:3];
function logic [7:0] f1_add(input logic [7:0] x, output logic [7:0] was); was = f1_n; f1_n = f1_n + x; f1_add = f1_n + 1; endfunction
task f1_put(input logic [1:0] i, input logic [7:0] x, inout logic [7:0] z); f1_v[i] <= x; if (x[0]) f1_v[i ^ 2'd1] <= z; z = z + x; endtask
always @(posedge clk or negedge rst_n) if (!rst_n) begin f1_n = 8'd213; f1_o <= 0; foreach (f1_v[i]) f1_v[i] <= 8'(i); end else begin : f1_b logic [7:0] w, t; w = (a + b); t = f1_add(a, w); f1_put(2'(b), t, w); f1_o <= w + t; if (f) void'(f1_add(1, w)); end
always_ff @(posedge clk) f1_h <= f1_v[2'(a)];
logic [7:0] f2_n, f2_h, f2_o; logic [7:0] f2_v [0:3];
function logic [7:0] f2_add(input logic [7:0] x, output logic [7:0] was); was = f2_n; f2_n = f2_n + x; return f2_n ^ was; endfunction
task f2_put(input logic [1:0] i, input logic [7:0] x, inout logic [7:0] z); f2_v[i] <= x; if (x[0]) f2_v[i ^ 2'd1] <= z; z = z + x; endtask
always @(negedge clk) begin : f2_b logic [7:0] w, t; w = (a - f1_o); t = f2_add((b[4] ? a : f1_o), w); if (f1_n[0]) f2_put(2'(t), t, w); f2_o <= w + t; if (b[6]) void'(f2_add(1, w)); end
always_ff @(negedge clk) f2_h <= f2_n + f2_h;
wire [7:0] h3_q0, h3_q1; H3 #(3) h30(.ck(clk), .rn(rst_n), .d(f2_n), .q(h3_q0)); H3 #(1) h31(.ck(clk), .rn(rst_n), .d((f1_o | f2_n)), .q(h3_q1));
always_ff @(negedge clk) if (f) h30.cfg <= (h31.sm.x & h3_q1);
always_ff @(negedge clk) if (h31.hold) h31.cfg = h30.cfg + h31.st;
wire [7:0] h4_q0, h4_q1; H4 #(3) h40(.ck(clk), .rn(rst_n), .d((f2_n[2] ? h3_q0 : f1_v[0])), .q(h4_q0)); H4 #(2) h41(.ck(clk), .rn(rst_n), .d(f2_n), .q(h4_q1));
always_ff @(negedge clk) if (h41.hold) h41.cfg = h40.cfg + h41.st;
logic [7:0] q5 = 8'd187; always_ff @(posedge h40.st[0]) if (h40.st[3]) q5 <= (q5 - f1_v[0]);
assign o = {f2_h, f1_o, h30.mem[0], h40.mem[3], f1_n, h3_q1, f2_n, h31.sm.x, f1_v[0], h3_q0, h4_q0, h41.bg.x, h4_q1, f2_o}; assign p = {1'b0, h31.hold, h41.hold};
endmodule
