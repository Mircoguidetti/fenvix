//C ca=6@1,cb=2@0,cc=2@0
module case_484502880(input ca, cb, cc, cd, input f, input [7:0] a, output logic [7:0] o, p, output logic q, output [7:0] y);
logic s1; always_latch if (cd) s1 = ca | f;
logic s2 = 1; always_ff @(posedge cc) s2 <= s1;
logic k3; always_latch if (s1) k3 = ~s2; wire s3 = ~s1 & ~k3;
logic k4; always_latch if (!ca) k4 = cb; wire s4 = ca & k4;
logic k5[2]; always_latch if (!s1) begin k5[0] = f; k5[1] = cc; end wire s5 = s1 & k5[1];
function automatic logic g6(input logic z); return z & s5; endfunction logic k6; always_latch if (!s2) k6 = g6(f); wire s6 = s2 & k6;
wire s7 = cd ^ cd;
always_ff @(negedge cb) o <= a; always_comb begin end
logic [7:0] m [4]; always_ff @(negedge s2) m[{f, cb}] <= a; assign p = m[a[1:0]];
always_ff @(posedge s6) q <= s6;
assign y = a + s5;
endmodule
