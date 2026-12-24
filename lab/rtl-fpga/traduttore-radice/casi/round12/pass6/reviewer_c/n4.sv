module n4(input clk, input [7:0] a, input [7:0] b, output logic [7:0] y, output logic [7:0] z);
  logic [7:0] m[2]; 
  function automatic [7:0] h(input [7:0] x); h = 0; for (int i=0;i<8;i++) if (x[i]) h = i; endfunction
  assign m = '{h(a), h(b)}; assign y = m[a[0]]; 
  logic [7:0] k[2]; always_ff @(posedge clk) k <= '{h(a), k[0]}; assign z = k[1];
endmodule
