module t(input clk, rst_n, en, we, input [3:0] a, b, input [7:0] d, e, output logic [7:0] q, r);
 typedef logic [7:0] a4 [4]; function automatic logic [7:0] sum(input a4 x); sum = 0; foreach (x[i]) sum += x[i]; endfunction a4 v; always_ff @(posedge clk) v[a[1:0]] <= d; assign q = sum(v), r = sum('{d,e,d,e});
endmodule
