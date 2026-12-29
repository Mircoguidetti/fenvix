module b(input logic clk, input logic [3:0] d); logic [3:0] r; always_ff @(posedge clk) r <= d ^ t.k; endmodule
module t(input logic clk, input logic [3:0] d, output logic [3:0] y, z); logic [3:0] k; for (genvar i=0;i<2;i++) begin : g b u(clk, d + i); end
 always_ff @(posedge clk) begin k <= g[0].u.r + g[1].u.r; g[1].u.r[0] <= d[3]; end assign y = g[1].u.r; assign z = k; 
endmodule
