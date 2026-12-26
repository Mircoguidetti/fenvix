// 1024 entries of a queue / CAM: valid, tag match, age, wakeup
module t5(input clk, input rst, input [1023:0] alloc, input [1023:0] free, input [1023:0] kill, input [1025:0] en, input [7:0] tag,
          output logic [1023:0] valid, output logic [1023:0] ready, output logic [1023:0] hit, output [1023:0] sel);
  logic [7:0] t [1024]; wire [1024:0] any; assign any[0] = 1'b0;
  genvar i; generate for (i = 0; i < 1024; i = i + 1) begin : E
    always_ff @(posedge clk) begin
      if (rst) begin valid[i] <= 1'b0; ready[i] <= 1'b0; end
      else begin
        if (alloc[i]) begin valid[i] <= 1'b1; t[i] <= tag; ready[i] <= en[i] | en[i+1]; end
        else if (free[i] | kill[i]) valid[i] <= 1'b0;
        if (valid[i] && t[i] == tag) ready[i] <= 1'b1;
        hit[i] <= valid[i] & (t[i] == tag);
      end
    end
    assign any[i+1] = any[i] | ready[i];
    assign sel[i] = ready[i] & ~any[i];
  end endgenerate
endmodule
