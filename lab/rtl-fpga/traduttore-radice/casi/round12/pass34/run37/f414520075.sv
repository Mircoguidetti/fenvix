//C clk=4@0,ck=4@1 rst_n
module H5 #(parameter int S = 1)(input ck, input rn, input [7:0] d, output [7:0] q);
  logic [7:0] st; logic [7:0] mem [0:3]; logic hold; logic [7:0] cfg = 8'h11;
  always_ff @(negedge ck) if (!rn) st <= S; else begin st <= mem[d[1:0]] + 1; mem[st[1:0]] = d; end
  assign hold = d[2] & rn;
  if (S > 1) begin : bg logic [7:0] x; always_comb x = st ^ mem[1]; assign q = x + {7'd0, hold}; end
  else begin : sm wire [7:0] x = ~st; assign q = x; end
endmodule
module case_414520075(input clk, input ck, input rst_n, input en, input f, input [7:0] a, input [7:0] b, output [63:0] o, output [1:0] p);
logic [0:2][0:1][3:0] t1; wire [1:0] j2 = b;
always_latch if (en) if (j2 < 2 && f) t1[0][j2] = 4'((a - b));
always_latch if (a[2]) if (j2 < 2 && f) t1[1][j2][1:0] = 4'(b);
always_latch if (f) if (j2 < 2 && f) t1[2][j2] = 4'((a + a));
wire [7:0] w3 = {t1[0][0], t1[2][1]};
wire [7:0] w4 = {4'd0, t1[1][f]};
wire [7:0] h5_q0, h5_q1; H5 #(1) h50(.ck(clk), .rn(rst_n), .d((w4 | 8'd233)), .q(h5_q0)); H5 #(3) h51(.ck(clk), .rn(rst_n), .d((a - b)), .q(h5_q1));
always_ff @(negedge clk) if (a[3]) h50.cfg <= ((en | w4[3]) ? h50.mem[3] : h50.st);

logic [7:0] q6; always_ff @(posedge ck or negedge rst_n) if (!rst_n) q6 <= 8'd97; else if (h5_q1[6]) q6 <= (h51.bg.x ^ 8'd125);
assign o = {h50.st, w3, w4, q6, h50.mem[3], h5_q0, h5_q1, h51.bg.x}; assign p = {1'b0, h51.hold};
endmodule
