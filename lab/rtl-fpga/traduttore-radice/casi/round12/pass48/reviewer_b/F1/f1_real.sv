module lane(input busy = 1'b1, input [7:0] d, output [7:0] y);   // the default is for who does not use the port
  assign y = busy ? d : 8'd0;
endmodule
module t(input [1:0] v, input hold, input [7:0] d, output [7:0] y, output logic [7:0] jobs);
  wire any = |v;
  lane u(.busy(any), .d, .y);
  wire run = any | hold;
  always_ff @(negedge run) jobs <= jobs + 8'd1;   // counts the jobs that have ended
endmodule
