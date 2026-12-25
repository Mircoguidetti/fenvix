module drv(inout tri [7:0] b, input en, input [7:0] d); assign b = en ? d : 8'hzz; endmodule
module t(input clk, input [2:0] en, input [7:0] a, input [7:0] c, output logic [7:0] q, output [7:0] o, output z);
  tri1 [7:0] bus; tri0 [7:0] bus0; logic [7:0] r=0;
  drv d0(bus,en[0],a); drv d1(bus,en[1]&~en[0],r); drv d2(bus,en[2]&~en[0]&~en[1],c);
  drv d3(bus0,en[2],bus); bufif1 (bus0[3], a[1], en[1]&~en[2]);
  always_ff @(posedge clk) r <= bus + bus0; assign q=r; assign o = bus0; assign z = (bus === 8'hzz);
endmodule
