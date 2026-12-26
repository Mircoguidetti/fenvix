module t(input [7:0] a, output [7:0] y);
  function automatic logic f(input logic signed [3:0] s); return s inside {5'd15, 5'd2}; endfunction
  localparam logic K = f(-1);     // 5'd15 has no sign, so s does not either: 01111 == 01111
  assign y = K ? a : ~a;
endmodule
