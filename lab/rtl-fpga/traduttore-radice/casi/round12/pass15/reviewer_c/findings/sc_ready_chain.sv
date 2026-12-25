module t(input clk, input [7:0] x, input iv, input rdy, output logic [7:0] y);
 logic [7:0] q [100]; logic [99:0] v; wire [100:0] r; assign r[100] = rdy; for (genvar i=0;i<100;i++) begin : g assign r[i] = !v[i] | r[i+1]; always_ff @(posedge clk) if (r[i]) begin v[i] <= (i==0) ? iv : v[(i+100-1)%100]; q[i] <= (i==0) ? x : q[(i+100-1)%100]; end end assign y = q[99];
endmodule
