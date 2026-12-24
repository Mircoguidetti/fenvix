module n3(input clk, input [7:0] a, input [7:0] b, output logic [7:0] y, output logic [7:0] z);
  typedef struct packed { logic [7:0] p; logic [7:0] q; } s;
  s m[2]; 
  function automatic [7:0] h(input [7:0] x); case (x[1:0]) 0: h = 1; 1: h = x; default: h = x + 1; endcase endfunction
  always_ff @(posedge clk) begin m <= '{'{h(a), b}, '{p: h(b), q: h(a)}}; end
  assign y = m[a[0]].p; assign z = m[1].q;
endmodule
