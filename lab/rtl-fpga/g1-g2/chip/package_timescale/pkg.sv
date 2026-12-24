// round 30: // chip package compiled under its own timescale; a task in it waits 3 time units
`timescale 1us/1ns
package wait_pkg;
  task automatic wait3();
    #3;
  endtask
endpackage
