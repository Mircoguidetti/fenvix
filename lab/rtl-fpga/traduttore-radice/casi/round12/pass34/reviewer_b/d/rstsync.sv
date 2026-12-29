module t(input logic clk, arst_n, d_v, input logic [7:0] d, output logic [7:0] q, output logic r_o, output logic [2:0] cnt);
 logic [1:0] rs; always_ff @(posedge clk or negedge arst_n) if (!arst_n) rs <= 0; else rs <= {rs[0],1'b1}; wire rst_n = rs[1]; assign r_o = rst_n; always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin q <= 8'h42; cnt <= '1; end else begin if (d_v) q <= q + d; cnt <= cnt - 1; end
endmodule
