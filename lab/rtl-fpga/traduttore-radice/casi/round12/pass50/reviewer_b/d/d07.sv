// clock mux without glitches, divider, gated domain, reset bridges
module rstb(input c, arn, output rn); reg [1:0] r; always @(posedge c or negedge arn) if (!arn) r <= 2'b00; else r <= {r[0], 1'b1}; assign rn = r[1]; endmodule
module d07(input ca, cb, arn, sel, en, input [3:0] d, output reg [3:0] q, output reg [3:0] n, output co);
  wire ra, rb, ro; rstb r0(ca, arn, ra); rstb r1(cb, arn, rb); reg [1:0] sa, sb; 
  always @(negedge ca or negedge ra) if (!ra) sa <= 0; else sa <= {sa[0], ~sel & ~sb[1]}; always @(negedge cb or negedge rb) if (!rb) sb <= 0; else sb <= {sb[0], sel & ~sa[1]};
  assign co = (ca & sa[1]) | (cb & sb[1]); rstb r2(co, arn, ro); reg l; always_latch if (!co) l <= en; wire g = co & l;
  always @(posedge co or negedge ro) if (!ro) n <= 0; else n <= n + 1; always @(posedge g or negedge ro) if (!ro) q <= 0; else q <= d ^ n;
endmodule
