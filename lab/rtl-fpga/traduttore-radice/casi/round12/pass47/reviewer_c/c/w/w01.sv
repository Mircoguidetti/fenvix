// reset by a synchroniser made of registers, enable of the clock from a register on the other edge, scan mux on the clock path
module w01 (input logic clk, arst_n, te, input logic [3:0] en, input logic [3:0][15:0] d, output logic [3:0][15:0] q, output logic [7:0] cnt, input logic div_en, output logic [7:0] c2);
  logic [1:0] rs; logic [3:0] el, gck; wire rst_n = te ? arst_n : rs[1]; logic dv; wire ck2 = te ? clk : dv;
  always_ff @(posedge clk or negedge arst_n) if (!arst_n) rs <= '0; else rs <= {rs[0], 1'b1};
  for (genvar i = 0; i < 4; i++) begin always_ff @(negedge clk or negedge rst_n) if (!rst_n) el[i] <= 0; else el[i] <= en[i]; assign gck[i] = clk & (el[i] | te); always_ff @(posedge gck[i] or negedge rst_n) if (!rst_n) q[i] <= '0; else q[i] <= d[i] + 16'(cnt); end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin cnt <= '0; dv <= 0; end else begin cnt <= cnt + 1; if (div_en) dv <= ~dv; end
  always_ff @(posedge ck2 or negedge rst_n) if (!rst_n) c2 <= '0; else c2 <= c2 + cnt[3:0];
endmodule
