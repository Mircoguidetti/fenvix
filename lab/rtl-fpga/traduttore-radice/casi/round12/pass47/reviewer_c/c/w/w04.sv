// histogram memory with read-modify-write pipeline and forwarding; 1024 x 32; init FSM; saturating; two write ports resolved by priority
module w04 (input logic clk, rst_n, input logic v, input logic [9:0] a, input logic signed [15:0] inc, input logic hv, input logic [9:0] ha, input logic [31:0] hd, output logic [31:0] rd, output logic bz);
  logic signed [31:0] m [1024]; logic [9:0] i; logic v1, v2; logic [9:0] a1, a2; logic signed [15:0] n1; logic signed [31:0] r1, w2; logic signed [32:0] s; wire signed [31:0] src = v2 && a2 == a1 ? w2 : r1;
  assign s = src + n1; assign bz = !(&i) ; logic dn;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin i <= '0; dn <= 0; v1 <= 0; v2 <= 0; end else begin if (!dn) begin i <= i + 1; dn <= &i; end v1 <= v && dn; v2 <= v1; end
  always_ff @(posedge clk) begin a1 <= a; a2 <= a1; n1 <= inc; r1 <= v1 && a1 == a ? (s > 33'sh7fffffff ? 32'sh7fffffff : s < -33'sh80000000 ? 32'sh80000000 : s[31:0]) : m[a]; w2 <= s > 33'sh7fffffff ? 32'sh7fffffff : s < -33'sh80000000 ? 32'sh80000000 : s[31:0];
    if (!dn) m[i] <= '0; else if (v1) m[a1] <= s > 33'sh7fffffff ? 32'sh7fffffff : s < -33'sh80000000 ? 32'sh80000000 : s[31:0]; if (hv && dn) m[ha] <= hd; rd <= m[ha]; end
endmodule
