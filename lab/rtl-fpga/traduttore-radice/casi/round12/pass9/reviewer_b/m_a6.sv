module t(input clk, input ena, enb, sel, input [7:0] d, output logic [7:0] qa, qb, output logic [2:0] rip, output gmux);
  logic sa1, sa2, sb1, sb2; logic div; 
  always_ff @(posedge clk) begin sa1 <= ~sel & ~sb2; sb1 <= sel & ~sa2; end always_ff @(negedge clk) begin sa2 <= sa1; sb2 <= sb1; end
  always_ff @(posedge clk) div <= ~div; assign gmux = (clk & sa2) | (div & sb2);
  always_ff @(posedge gmux) if (ena) qa <= d; always_ff @(negedge gmux) if (enb) qb <= qa;
  always_ff @(posedge clk) rip[0] <= ~rip[0]; always_ff @(negedge rip[0]) rip[1] <= ~rip[1]; always_ff @(negedge rip[1]) rip[2] <= ~rip[2];
endmodule
