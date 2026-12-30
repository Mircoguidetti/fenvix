module h1(input logic [7:0] a, output logic [7:0] y); wire [7:0] n = 3, m = 0; logic [7:0] j; always_comb begin j = n; y = 1; if (j != 0) begin j = m; y = a ^ ((8'd100 / j) + 8'd1); end end endmodule
module h2(input logic [7:0] a, output logic [7:0] y); wire [7:0] n = 3, m = 0; 
 function automatic logic [7:0] f(input logic [7:0] x, input logic [7:0] j); logic [7:0] r; r = 9;  if (j != 0) begin j = m; r = x ^ ((8'd100 / j) + 8'd1); end return r; endfunction
 assign y = f(a, n); endmodule
module h3(input logic [7:0] a, output logic [7:0] y); wire [1:0][7:0] n = {8'd3, 8'd0}; assign y = n[1] != 0 ? a ^ ((8'd100 / n[0]) + 8'd1) : 0; endmodule
module h4(input logic [7:0] a, output logic [7:0] y); wire [7:0] n [2]; assign n[0] = 0; assign n[1] = 3; assign y = n[1] != 0 ? a ^ ((8'd100 / n[0]) + 8'd1) : 0; endmodule
module h5s(input logic [7:0] a, n, output logic [7:0] y); assign y = n == 0 ? a : a ^ ((8'd100 / n) + 8'd1); endmodule
module h5(input logic [7:0] a, output logic [7:0] y, z); h5s u(a, 8'd0, y); h5s v(a, 8'd3, z); endmodule
module h6(input logic [7:0] a, output logic [7:0] y); wire [7:0] n = 0; assign y = (n != 0 || a[0]) ? a ^ ((8'd100 / n) + 8'd1) : 0; endmodule
