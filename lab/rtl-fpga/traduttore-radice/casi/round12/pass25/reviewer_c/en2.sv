// thresholds around a centre, worked out from an offset with a sign
module top(input clk, input [15:0] cnt, output logic hit, output ok, output [15:0] c, output [7:0] d, e, output [15:0] g);
  localparam int CENTRE = 256, OFS = -64;
  localparam logic signed [7:0] TRIM = -100;
  typedef enum logic [15:0] {TRIG = CENTRE + OFS / 4, LAST = CENTRE} th_t;   // 256 - 16 = 240
  typedef enum logic [7:0] {T1 = TRIM >>> 2} t_t;                            // same width: e7
  typedef enum logic [15:0] {T2 = TRIM + 200} u_t;                           // 100
  always_ff @(posedge clk) hit <= cnt == TRIG;
  assign c = TRIG, d = T1, e = 8'(TRIM >>> 2), g = T2;
  assign ok = cnt == 16'd240;
endmodule
