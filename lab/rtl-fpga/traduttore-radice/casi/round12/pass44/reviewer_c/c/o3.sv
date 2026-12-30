// several processes on one struct / one array: fields by different always_ff, lanes by generate with two clocks, memory with 2 write ports of one clock, negative and shifted ranges, -: selects
module o3 (input logic ca, cb, rn, input logic [3:0] v, input logic signed [7:0] d [3:-4], input logic [2:0] a, b, input logic [15:0] x, y, output logic [15:0] ra, rb, output logic signed [10:0] s, output logic [47:0] o, output logic [4:-3] z, input logic signed [2:0] zi, output logic [15:8] hb, input logic [3:0] hi);
  typedef struct packed {logic v; logic [6:0] t; logic signed [7:0] val; logic [3:0][7:0] l;} f_t; f_t f; assign o = f;
  always_ff @(posedge ca or negedge rn) if (!rn) f.v <= 0; else f.v <= v[0]; always_ff @(posedge ca) begin if (v[0]) f.t <= f.t + 7'(x[3:0]); if (f.v) f.val <= f.val + d[zi]; end
  for (genvar i = 0; i < 4; i++) if (i % 2) begin : a_ always_ff @(posedge ca) if (v[i]) f.l[i] <= x[8*(i/2) +: 8]; end else begin : b_ always_ff @(posedge cb) if (v[i]) f.l[i] <= y[8*(i/2)+7 -: 8]; end
  logic [15:0] m [8:1]; always @(posedge ca) if (v[1]) m[a + 4'd1] <= x; always @(posedge ca) if (v[2]) m[b + 4'd1][15:8] <= y[7:0]; always_ff @(posedge ca) begin ra <= m[a + 4'd1]; rb <= m[4'(b) + 1]; end
  always_comb begin s = '0; foreach (d[i]) s += 11'(d[i]) * (i < 0 ? -11'sd1 : 11'sd1); end
  always_ff @(posedge cb or negedge rn) if (!rn) z <= 8'h81; else begin z[zi] <= v[3]; if (v[2]) z[-3 +: 2] <= x[1:0]; if (hi >= 8) hb[hi] <= v[1]; end
endmodule
