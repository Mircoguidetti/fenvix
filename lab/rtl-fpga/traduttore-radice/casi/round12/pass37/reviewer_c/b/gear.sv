module gearbox #(parameter int I=512, O=96) (input logic clk, rst_n, iv, output logic ir, input logic [I-1:0] id, output logic ov, input logic ordy, output logic [O-1:0] od);
  logic [I+O-1:0] sh; logic [$clog2(I+O+1)-1:0] n;
  assign ir = n < O; assign ov = n >= O; assign od = sh[O-1:0];
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin sh<='0; n<='0; end else if (iv&&ir) begin sh <= (sh & ((608'(1)<<n)-1)) | (608'(id) << n); n <= n + 10'(I); end else if (ov&&ordy) begin sh <= sh >> O; n <= n - 10'(O); end
endmodule
