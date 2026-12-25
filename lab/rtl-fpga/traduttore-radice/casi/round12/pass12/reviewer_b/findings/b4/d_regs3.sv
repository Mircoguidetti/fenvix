//T d_regs3
module d_regs3(input logic clk, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [7:0] z);
logic [7:0] r1=0, r2=0, p1=0, p2=0; always_ff @(posedge clk) begin r1 <= a; p1 <= r1; end always_ff @(posedge clk) begin r2 <= a; p2 <= r2; end assign y = p1/p2; assign z = {p1[3:0],r1[3:0]} / {p2[3:0],r2[3:0]};
endmodule
