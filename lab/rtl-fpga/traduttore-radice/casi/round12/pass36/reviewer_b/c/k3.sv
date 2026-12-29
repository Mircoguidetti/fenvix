module icg(input clk, en, te, output g); logic q; always_latch if (!clk) q <= en | te; assign g = clk & q; endmodule
module k3(input clk, rst_n, input [3:0] en, input te, input [31:0] d, output logic [31:0] q, output logic [7:0] s, input scan_ck, input tm);
 logic [3:0] g; for (genvar i=0;i<4;i++) begin icg u(clk, en[i], te, g[i]); always_ff @(posedge g[i] or negedge rst_n) if (!rst_n) q[8*i+:8] <= '0; else q[8*i+:8] <= d[8*i+:8] + q[8*i+:8]; end
 wire ck = tm ? scan_ck : clk; always_ff @(posedge ck) s <= {s[6:0], q[0]};
endmodule
