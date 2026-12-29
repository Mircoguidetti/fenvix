module t(input clk, input rst_n, input [3:0] en, input [3:0][7:0] d, output logic [7:0] q [3:0], output logic [9:0] sum); logic [3:0] rc; // ripple counter + reset synchroniser + clock muxed domains
  genvar i; generate for (i = 0; i < 4; i++) begin : r if (i == 0) begin always_ff @(posedge clk or negedge rst_n) if (!rst_n) rc[0] <= 0; else rc[0] <= ~rc[0]; end else begin always_ff @(negedge rc[i-1] or negedge rst_n) if (!rst_n) rc[i] <= 0; else rc[i] <= ~rc[i]; end
   always_ff @(posedge rc[i], negedge rst_n) if (!rst_n) q[i] <= '0; else if (en[i]) q[i] <= d[i] + (i > 0 ? q[(i + 3) % 4] : 8'd1); end endgenerate
  always_comb begin sum = '0; foreach (q[k]) sum += q[k]; end
endmodule
