//C h03 clk=2
// round robin with masks written with functions, tree plru, one hot mux by streaming, priority encoder with casez, gray, thermometer, leading one by generate
module h03 #(parameter N = 16)(input clk, rst_n, input [N-1:0] r, input adv, output logic [N-1:0] g, output logic [$clog2(N)-1:0] b, output logic [4:0] lo, output logic [N-1:0] th, rv, output logic [N-1:0] g2, output logic any, input [N-1:0][7:0] d, output logic [7:0] o, output logic [3:0] cz, output logic [1:0][7:0] sr);
  logic [N-1:0] m; wire [N-1:0] rm = r & m, l = rm & (~rm + 1'b1), h = r & (~r + 1'b1); assign g = |rm ? l : h; assign any = |r;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) m <= '1; else if (adv && any) m <= ~((g - 1'b1) | g);
  always_comb begin b = '0; foreach (g[i]) if (g[i]) b |= i[$clog2(N)-1:0]; o = '0; for (int i = 0; i < N; i++) o |= d[i] & {8{g[i]}}; end
  for (genvar i = 0; i < N; i++) begin : t assign th[i] = i < b; assign rv[i] = r[N-1-i]; if (i == 0) assign g2[i] = r[0]; else assign g2[i] = r[i] & ~|r[i-1:0]; end
  always_comb casez (r[7:0]) 8'b1???_????: cz = 7; 8'b01??_????: cz = 6; 8'b001?_????: cz = 5; 8'b0001_????: cz = 4; 8'b0000_1???: cz = 3; 8'b0000_01??: cz = 2; 8'b0000_001?: cz = 1; 8'b0000_0001: cz = 0; default: cz = 4'hf; endcase
  always_comb begin lo = 5'd16; for (int i = 0; i < N; i++) if (r[N-1-i]) begin lo = 5'(i); break; end end
  assign sr = {<<4{r}};
endmodule
