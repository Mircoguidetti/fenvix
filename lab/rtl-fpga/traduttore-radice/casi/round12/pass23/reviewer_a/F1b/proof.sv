//# proof
module t(input clk, input signed [15:0] x, output logic [31:0] y, output logic [31:0] z);
  function automatic logic [31:0] scale(input logic signed [15:0] v);   // also called for RESET
    return 32'h0001_0000 + 32'((v * 3) >>> 3);
  endfunction
  function automatic logic [31:0] scale2(input logic signed [15:0] v);  // the same text, called only at run time
    return 32'h0001_0000 + 32'((v * 3) >>> 3);
  endfunction
  localparam logic [31:0] RESET = scale(-16'sd800);
  logic [31:0] k; assign k = RESET;
  assign y = scale(x), z = scale2(x);
endmodule
