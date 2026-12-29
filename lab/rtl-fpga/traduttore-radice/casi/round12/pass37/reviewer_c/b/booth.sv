module csa #(parameter int W=32) (input logic [W-1:0] a,b,c, output logic [W-1:0] s, k);
  assign s = a^b^c; assign k = {((a&b)|(b&c)|(a&c)), 1'b0}; endmodule
module booth #(parameter int N=16) (input logic clk, input logic sgn, input logic [N-1:0] x, y, output logic [2*N-1:0] p);
  localparam int PP = N/2+1; localparam int W=2*N;
  logic [N+1:0] xe; logic [N+2:0] ye; logic [W-1:0] pp [PP]; logic [W-1:0] s [PP+1], c [PP+1];
  assign xe = {{2{sgn & x[N-1]}}, x}; assign ye = {{2{sgn & y[N-1]}}, y, 1'b0};
  for (genvar i=0;i<PP;i++) begin : g
    logic [2:0] sel; assign sel = ye[2*i +: 3]; logic signed [N+2:0] m;
    always_comb unique casez (sel) 3'b000, 3'b111: m = '0; 3'b001, 3'b010: m = $signed(xe); 3'b011: m = $signed({xe, 1'b0}); 3'b100: m = -$signed({xe, 1'b0}); 3'b101, 3'b110: m = -$signed(xe); endcase
    assign pp[i] = W'(m) << (2*i);
    csa #(W) u(.a(s[i]), .b(c[i]), .c(pp[i]), .s(s[i+1]), .k(c[i+1]));
  end
  assign s[0]='0; assign c[0]='0;
  always_ff @(posedge clk) p <= s[PP] + c[PP];
endmodule
