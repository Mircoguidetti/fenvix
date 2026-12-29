module t(input logic clk, clkb, rst, en, input logic [7:0] a, input logic [2:0] s, output logic [7:0] y, output logic [7:0] z);
logic [7:0] w [0:4]; assign w[0]=a^8'(s);
logic [7:0] q; initial q = w[2] + 1; always_ff @(posedge clk) begin q<=q+w[2]; for(int i=1;i<5;i++) w[i]<=w[i-1]; end assign y=q; assign z=w[4];
endmodule
//C clk=2
