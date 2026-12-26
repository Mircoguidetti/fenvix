//C clk=4@0 rst_n
module H4 #(parameter int S = 1)(input ck, input rn, input [7:0] d, output [7:0] q);
  logic [7:0] st; logic [7:0] mem [0:3]; logic hold; logic [7:0] cfg = 8'h11;
  always_ff @(posedge ck) if (!rn) st <= S; else begin st <= mem[d[1:0]] + 1;  end
  assign hold = d[2] & rn;
  if (S > 1) begin : bg logic [7:0] x; always_comb x = st ^ mem[1]; assign q = x + {7'd0, hold}; end
  else begin : sm wire [7:0] x = ~st; assign q = x; end
endmodule
module case_1627006014(input clk, input rst_n, input en, input f, input [7:0] a, input [7:0] b, output [111:0] o, output [1:0] p);
logic [7:0] g1_q [0:3];
for (genvar g = 0; g < 4; g++) begin : g1 logic [7:0] t; if (g[0] == 0) begin : e always_ff @(posedge clk or negedge rst_n) if (!rst_n) g1_q[g] <= 8'(g * 7); else if (f) g1_q[g] <= g1_q[(g + 3) % 4] + t; end
  else begin : o always_ff @(negedge clk) g1_q[g] <= g1_q[(g + 3) % 4] ^ t; end
  always_latch if (clk ^ g[0]) t = a; end
struct packed {logic c; logic r; logic [5:0] x;} k2; assign k2.c = ~clk; assign k2.r = rst_n; assign k2.x = 6'((f ? g1_q[3] : a));
logic [0:3][7:0] g3_q;
for (genvar g = 0; g < 4; g++) begin : g3 logic [7:0] t; if (g[0] == 1) begin : e always_ff @(posedge k2.c or negedge rst_n) if (!rst_n) g3_q[g] <= 8'(g * 7); else if (f) g3_q[g] <= (g > 0 ? g3_q[(g + 3) % 4] : (f ? g1_q[3] : g1[3].t)) + t; end
  else begin : o always_ff @(posedge k2.c) g3_q[g] <= (g > 0 ? g3_q[(g + 3) % 4] : (f ? g1_q[3] : g1[3].t)) ^ t; end
  always_comb t = (g1[3].t ^ a) + 8'(g); end
wire [7:0] h4_q0, h4_q1; H4 #(3) h40(.ck(k2.c), .rn(rst_n), .d((g3_q[3] - 8'd123)), .q(h4_q0)); H4 #(2) h41(.ck(k2.c), .rn(rst_n), .d({g3_q[0][0:0], g3[3].t[7:4]}), .q(h4_q1));

logic [7:0] q5; always_ff @(posedge clk) q5 <= {h41.bg.x[3:0], g1_q[3][7:4]};
assign o = {g3_q[1], h40.mem[3], h4_q0, g1_q[3], q5, g1_q[0], g1_q[1], g1[3].t, h40.st, g3[3].t, g3_q[3], h41.bg.x, g1_q[2], h4_q1}; assign p = {1'b0, h41.hold};
endmodule
