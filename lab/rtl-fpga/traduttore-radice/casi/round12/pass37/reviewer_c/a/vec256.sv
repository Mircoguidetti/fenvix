module vec #(parameter int L=256) (input logic clk, rst_n, input logic v, input logic [2:0] op, input logic [1:0] sew, input logic [L*8-1:0] a, b, input logic [L-1:0] m, output logic [L*8-1:0] y, output logic [L-1:0] cmp, output logic signed [31:0] red);
  logic [L*8-1:0] r8, r16; logic [L-1:0] c;
  always_comb begin
    r8='0; r16='0; c='0;
    foreach (c[i]) begin
      automatic logic signed [7:0] x = a[i*8+:8]; automatic logic signed [7:0] z = b[i*8+:8]; automatic logic signed [8:0] s;
      case (op) 3'd0: begin s = x + z; r8[i*8+:8] = s > 127 ? 8'h7f : s < -128 ? 8'h80 : s[7:0]; end
        3'd1: r8[i*8+:8] = x > z ? x : z; 3'd2: r8[i*8+:8] = $unsigned(x) >> z[2:0]; 3'd3: r8[i*8+:8] = x >>> z[2:0];
        3'd4: r8[i*8+:8] = 8'((16'(x) * 16'(z) + 16'sd64) >>> 7); 3'd5: r8[i*8+:8] = (x < 0) ? -x : x; default: r8[i*8+:8] = x ^ z; endcase
      c[i] = x < z;
    end
    for (int i=0;i<L/2;i++) begin
      logic signed [15:0] x16, z16; {x16, z16} = {a[i*16+:16], b[i*16+:16]};
      r16[i*16+:16] = op[0] ? x16 - z16 : x16 + z16;
    end
  end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin y<='0; cmp<='0; red<='0; end else if (v) begin
    for (int i=0;i<L;i++) if (m[i]) y[i*8+:8] <= sew==0 ? r8[i*8+:8] : r16[i*8+:8];
    cmp <= c & m; 
    begin automatic logic signed [31:0] acc = red; for (int i=0;i<L;i++) if (m[i]) acc += 32'(signed'(a[i*8+:8]) * signed'(b[i*8+:8])); red <= acc; end
  end
endmodule
