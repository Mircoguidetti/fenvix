module t(input clk, input [7:0] a, input [511:0] d, output logic [511:0][7:0] q);
 for (genvar i=0;i<512;i++) begin : g always_ff @(posedge clk) begin if (i > 0 && d[i-1]) q[i] <= 0;
 else if (a == 8'd0) q[i] <= q[i] + 8'd0;
 else if (a == 8'd1) q[i] <= q[i] + 8'd1;
 else if (a == 8'd2) q[i] <= q[i] + 8'd2;
 else if (a == 8'd3) q[i] <= q[i] + 8'd3;
 else if (a == 8'd4) q[i] <= q[i] + 8'd4;
 else if (a == 8'd5) q[i] <= q[i] + 8'd5;
 else if (a == 8'd6) q[i] <= q[i] + 8'd6;
 else if (a == 8'd7) q[i] <= q[i] + 8'd0;
 else if (a == 8'd8) q[i] <= q[i] + 8'd1;
 else if (a == 8'd9) q[i] <= q[i] + 8'd2;
 else if (i > 0) q[i] <= {7'd0, d[i-1]}; end end endmodule
