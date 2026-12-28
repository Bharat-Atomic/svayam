Part of the real world where the
information comes from is called the
domain.

This info is turned into data for the
program to process. Once that is done
the data is turned back into information.
The "model-view-controller" pattern
is used to separate the processing step
from the info->data and data->info
translation steps.

We can represent Information as Data and
interpret Data as Information using a
*Data Definition* which includes:

A) Name of a collection of data - a class
of data

B) And shows

- How to create elements of this class
  of data
- How to decide whether some arbitrary
  piece of data belongs to this class

FUNCTION

1. Express how you wish to represent
   information as data
2. Write down a signature, a statement of
   purpose, and a function header. 
   a. Signature: write down the class(es)
      to which the input(s) belong, followed
      by an arrow, and then the class to 
      which the output belongs. 
   b. Purpose Statement: the shortest
      possible answer to "what does this
      function compute?"
   c. Header (or a stub): write the function, 
      except, just put any piece of data that
      belongs to the output class in the body
      of the function
3. Add some functional examples between the 
   purpose statement and the header. Choose
   examples from each input class, and consider
   all possible inputs.
4. Take inventory by replacing the function's 
   body with a template, this reminds us of 
   what things we have when making the body of 
   the functions. 
5. Code, i.e. replace the body of the function
   with an actual expression that does what the
   purpose statement and examples promise. 
6. Test the function on the examples that you
   worked out before. If the results don't
   match, the following might be possible:
   a. The expected output you calculated is wrong
   b. The function definition computes the wrong
      result (bug)
   c. Both a) and b) apply. If so, start by
      checking the validity of a) first. 

WORLD

