;;;; mopdoc.lisp --- Implment documentation for MOP

(uiop:define-package #:mopdoc
  (:use :c2mop)
  (:documentation
   "MOPDoc exports nothing.
This is generated from https://www.lispworks.com/documentation/lw80/MOP/mop/dictionary.html"))

(cl:in-package :mopdoc)

(cl:defparameter *lw-doc-url*
  "https://www.lispworks.com/documentation/lw80/MOP/mop/dictionary.html")

(cl:defun %def-doc (name doc)
  (cl:ignore-errors
   (cl:let ((function (cl:symbol-function name)))
     (cl:setf (cl:documentation function cl:t) doc))))

(cl:defmacro def-doc (name doc)
  "(setf (documentation ,name t) ,doc)"
  `(%def-doc ',name ,doc))

(cl:defun %def-generic-doc (name doc lambda-doc)
  (cl:ignore-errors
   (cl:let ((function (cl:symbol-function name)))
     (cl:setf (cl:documentation function cl:t)
              (cl:with-output-to-string (document)
                (cl:write-line doc document)
                (cl:ignore-errors
                 (cl:loop
                    :for (lambda-list docstring) :in lambda-doc
                    :for method := (cl:find-method
                                    function
                                    ()
                                    (cl:loop
                                       :for var :in lambda-list
                                       :if (cl:listp var)
                                         :collect (cl:or (cl:find-class (cl:second var) cl:nil)
                                                         (cl:find-class cl:t))
                                       :else
                                         :collect (cl:find-class cl:t))
                                    cl:nil)
                    :if method
                      :do (cl:setf (cl:documentation method cl:t) docstring)
                    :else
                      :do (cl:format document "~&~%Methods:~% ~A~%~A~%" lambda-list docstring)))
                (cl:format document "~&~%See ~A#~(~A~)" *lw-doc-url* name))))))

(cl:defmacro def-generic-doc (name doc cl:&rest lambda-doc)
  "Syntax:

    (def-generic-doc name
      docstring
      ((class class) docstring))
"
  `(%def-generic-doc ',name ,doc ',lambda-doc))



(def-generic-doc add-dependent
  "Adds dependent to the dependents of metaobject.
If dependent is already in the set of dependents it is not added again
(no error is signaled).

Parameters:
+ METAOBJECT: a class or generic function metaobject.
+ DEPENDENT:  an object.

Return Values:
The value returned by this generic function is unspecified.

The generic function `map-dependents' can be called to access the set of
dependents of a class or generic function. The generic function
`remove-dependent' can be called to remove an object from the set of
dependents of a class or generic function. The effect of calling
`add-dependent' or `remove-dependent' while a call to `map-dependents' on
the same class or generic function is in progress is unspecified.

The situations in which `add-dependent' is called are not specified."
  (((class standard-class) dependent)
   "No behavior is specified for this method beyond that which is
specified for the generic function.

This method cannot be overridden unless the following methods are
overridden as well:

 remove-dependent (standard-class t)
 map-dependents (standard-class t)
")
  (((class funcallable-standard-class) dependent)
   "No behavior is specified for this method beyond that which is
specified for the generic function.

This method cannot be overridden unless the following methods are
overridden as well:

 remove-dependent (funcallable-standard-class t)
 map-dependents (funcallable-standard-class t)
")
  (((generic-function standard-generic-function) dependent)
   "No behavior is specified for this method beyond that which is
specified for the generic function.

This method cannot be overridden unless the following methods are
overridden as well:

 remove-dependent (standard-generic-function t)
 map-dependents (standard-generic-function t)
"))

(def-generic-doc add-direct-method
  "Maintain a set of backpointers from a specializer to the set of
methods specialized to it.
If method is already in the set, it is not added again (no error is
signaled).

Parameters:
+ SPECIALIZER: a specializer metaobject.
+ METHOD:      a method metaobject.

Return Values:
The value returned by this generic function is unspecified.

This set can be accessed as a list by calling the generic function
specializer-direct-methods. Methods are removed from the set by
remove-direct-method.

The generic function add-direct-method is called by add-method
whenever a method is added to a generic function. It is called once
for each of the specializers of the method. Note that in cases where a
specializer appears more than once in the specializers of a method,
this generic function will be called more than once with the same
specializer as argument.

The results are undefined if the specializer argument is not one of
the specializers of the method argument."
  (((specializer class) (method method))
   "This method implements the behavior of the generic function for
class specializers. No behavior is specified for this method beyond
that which is specified for the generic function.

This method cannot be overridden unless the following methods are
overridden as well:

 remove-direct-method (class method)
 specializer-direct-generic-functions (class)
 specializer-direct-methods (class)
")
  (((specializer eql-specializer) (method method))
   "This method implements the behavior of the generic function for
eql specializers. No behavior is specified for this method beyond that
which is specified for the generic function."))

(def-generic-doc add-direct-subclass
  "Maintain a set of backpointers from a class to its direct
subclasses. This generic function adds subclass to the set of direct
subclasses of superclass.

Parameters:
+ SUPERCLASS: a class metaobject.
+ SUBCLASS:   a class metaobject.

Return Values:
The value returned by this generic function is unspecified.

When a class is reinitialized, this generic function is called once
for each added direct superclass of the class. The generic function
remove-direct-subclass is called once for each deleted direct
superclass of the class.

See "
  (((superclass class) (subclass class))
   "No behavior is specified for this method beyond that which is
specified for the generic function.

This method cannot be overridden unless the following methods are
overridden as well:

 remove-direct-subclass (class class)
 class-direct-subclasses (class)
"))

(def-generic-doc add-method
  "Associates an unattached method with a generic function.

Parameters:
+ GENERIC-FUNCTION: a generic function metaobject.
+ METHOD:           a method metaobject.

Return Values:
The generic-function argument is returned.

An error is signaled if the lambda list of the method is not congruent
with the lambda list of the generic function. An error is also
signaled if the method is already associated with some other generic
function.

If the given method agrees with an existing method of the generic
function on parameter specializers and qualifiers, the existing method
is removed by calling remove-method before the new method is
added. See the section of the CLOS Specification called ``Agreement on
Parameter Specializers and Qualifiers'' for a definition of agreement
in this context.

Associating the method with the generic function then proceeds in four
steps:
(i)   add method to the set returned by generic-function-methods
      and arrange for method-generic-function to return generic-function;
(ii)  call add-direct-method for each of the method's specializers;
(iii) call compute-discriminating-function and install its result with
      set-funcallable-instance-function; and (iv) update the dependents of
      the generic function.

The generic function add-method can be called by the user or the
implementation."
  (((generic-function standard-generic-function) (method standard-method))
   "No behavior is specified for this method beyond that which is
specified for the generic function."))

(def-generic-doc allocate-instance
  "Create a new, uninitialized instance of a class.
The interpretation of the concept of an ``uninitialized'' instance
depends on the class metaobject class.

Parameters:
+ CLASS:    a class metaobject.
+ INITARGS: consists of alternating initialization argument names and values.

Return Values:
The value returned is a newly allocated instance of class.

Before allocating the new instance, class-finalized-p is called to see
if class has been finalized. If it has not been finalized,
finalize-inheritance is called before the new instance is allocated."
  (((class standard-class) &rest initargs)
   "This method allocates storage in the instance for each slot with
allocation :instance. These slots are unbound. Slots with any other
allocation are ignored by this method (no error is signaled).")
  (((class funcallable-standard-class) &rest initargs)
   "This method allocates storage in the instance for each slot with
allocation :instance. These slots are unbound. Slots with any other
allocation are ignored by this method (no error is signaled).

The funcallable instance function of the instance is undefined---the
results are undefined if the instance is applied to arguments before
set-funcallable-instance-function has been used to set the funcallable
instance function.")
  (((class built-in-class) &rest initargs)
   "This method signals an error."))

(def-generic-doc compute-applicable-methods
  "Determines the method applicability of a generic function given a
list of required arguments. The returned list of method metaobjects is
sorted by precedence order with the most specific method appearing
first. If no methods are applicable to the supplied arguments the
empty list is returned.

Parameters:
+ GENERIC-FUNCTION: a generic function metaobject.
+ ARGUMENTS:        a list of objects.

Return Values:
This generic function returns a possibly empty list of method metaobjects.

When a generic function is invoked, the discriminating function must
determine the ordered list of methods applicable to the
arguments. Depending on the generic function and the arguments, this
is done in one of three ways: using a memoized value; calling
compute-applicable-methods-using-classes; or calling
compute-applicable-methods. (Refer to the description of
compute-discriminating-function for the details of this process.)

The arguments argument is permitted to contain more elements than the
generic function accepts required arguments; in these cases the extra
arguments will be ignored. An error is signaled if arguments contains
fewer elements than the generic function accepts required arguments.

The list returned by this generic function will not be mutated by the
implementation. The results are undefined if a portable program
mutates the list returned by this generic function."
  (((generic-function standard-generic-function) arguments)
   "This method signals an error if any method of the generic function
has a specializer which is neither a class metaobject nor an eql
specializer metaobject.

Otherwise, this method computes the sorted list of applicable methods
according to the rules described in the section of the CLOS
Specification called ``Method Selection and Combination.''

This method can be overridden. Because of the consistency requirements
between this generic function and
compute-applicable-methods-using-classes, doing so may require also
overriding compute-applicable-methods-using-classes
(standard-generic-function t)."))

(def-generic-doc compute-applicable-methods-using-classes
  "Attempt to determine the method applicability of a generic function
given only the classes of the required arguments.

Parameters:
+ GENERIC-FUNCTION: a generic function metaobject.
+ CLASSES:          a list of class metaobjects.

Return Values:
This generic function returns two values.
+ The first is a possibly empty list of method metaobjects.
+ The second is either true or false.

If it is possible to completely determine the ordered list of
applicable methods based only on the supplied classes, this generic
function returns that list as its first value and true as its second
value. The returned list of method metaobjects is sorted by precedence
order, the most specific method coming first. If no methods are
applicable to arguments with the specified classes, the empty list and
true are returned.

If it is not possible to completely determine the ordered list of
applicable methods based only on the supplied classes, this generic
function returns an unspecified first value and false as its second
value.

When a generic function is invoked, the discriminating function must
determine the ordered list of methods applicable to the
arguments. Depending on the generic function and the arguments, this
is done in one of three ways: using a memoized value; calling
compute-applicable-methods-using-classes; or calling
compute-applicable-methods. (Refer to the description of
compute-discriminating-function for the details of this process.)

The following consistency relationship between
compute-applicable-methods-using-classes and
compute-applicable-methods must be maintained: for any given generic
function and set of arguments, if
compute-applicable-methods-using-classes returns a second value of
true, the first value must be equal to the value that would be
returned by a corresponding call to compute-applicable-methods. The
results are undefined if a portable method on either of these generic
functions causes this consistency to be violated.

The list returned by this generic function will not be mutated by the
implementation. The results are undefined if a portable program
mutates the list returned by this generic function."
  (((generic-function standard-generic-function) classes)
   "If any method of the generic function has a specializer which is
neither a class metaobject nor an eql specializer metaobject, this
method signals an error.

In cases where the generic function has no methods with eql
specializers, or has no methods with eql specializers that could be
applicable to arguments of the supplied classes, this method returns
the ordered list of applicable methods as its first value and true as
its second value.

Otherwise this method returns an unspecified first value and false as
its second value.

This method can be overridden. Because of the consistency requirements
between this generic function and compute-applicable-methods, doing so
may require also overriding compute-applicable-methods
(standard-generic-function t).

Notes:

This generic function exists to allow user extensions which alter
method lookup rules, but which base the new rules only on the classes
of the required arguments, to take advantage of the class-based method
lookup memoization found in many implementations. (There is of course
no requirement for an implementation to provide this optimization.)

Such an extension can be implemented by two methods, one on this
generic function and one on compute-applicable-methods.  Whenever the
user extension is in effect, the first method will return a second
value of true. This should allow the implementation to absorb these
cases into its own memoization scheme.

To get appropriate performance, other kinds of extensions may require
methods on compute-discriminating-function which implement their own
memoization scheme."))

(def-generic-doc compute-class-precedence-list
  "Determine the class precedence list of a class.

Parameters:
+ CLASS: a class metaobject.

Return Values:
The value returned by this generic function is a list of class metaobjects.

The result is a list which contains each of class and its superclasses
once and only once. The first element of the list is class and the
last element is the class named t.

All methods on this generic function must compute the class precedence
list as a function of the ordered direct superclasses of the
superclasses of class. The results are undefined if the rules used to
compute the class precedence list depend on any other factors.

When a class is finalized, finalize-inheritance calls this generic
function and associates the returned value with the class
metaobject. The value can then be accessed by calling
class-precedence-list.

The list returned by this generic function will not be mutated by the
implementation. The results are undefined if a portable program
mutates the list returned by this generic function."
  (((class class))
   "This method computes the class precedence list according to the
rules described in the section of the CLOS Specification called
``Determining the Class Precedence List.''

This method signals an error if class or any of its superclasses is a
forward referenced class.

This method can be overridden."))

(def-generic-doc compute-default-initargs
  "Determine the default initialization arguments for a class.

Parameters:
+ CLASS: a class metaobject.

Return Values:
The value returned by this generic function is a list of canonicalized
default initialization arguments.

Purpose:
The result is a list of canonicalized default initialization
arguments, with no duplication among initialization argument names.

All methods on this generic function must compute the default
initialization arguments as a function of only: (i) the class
precedence list of class, and (ii) the direct default initialization
arguments of each class in that list. The results are undefined if the
rules used to compute the default initialization arguments depend on
any other factors.

When a class is finalized, finalize-inheritance calls this generic
function and associates the returned value with the class
metaobject. The value can then be accessed by calling
class-default-initargs.

The list returned by this generic function will not be mutated by the
implementation. The results are undefined if a portable program
mutates the list returned by this generic function.

Methods:
(standard-class)
(funcallable-standard-class)

These methods compute the default initialization arguments according
to the rules described in the section of the CLOS Specification called
``Defaulting of Initialization Arguments.''

These methods signal an error if class or any of its superclasses is a
forward referenced class.

These methods can be overridden.")

(def-generic-doc compute-discriminating-function
  "Determine the discriminating function for a generic function.
When a generic function is called, the installed discriminating
function is called with the full set of arguments received by the
generic function, and must implement the behavior of calling the
generic function: determining the ordered set of applicable methods,
determining the effective method, and running the effective method.

Parameters:
+ GENERIC-FUNCTION argument is a generic function metaobject.

Return Values:

The value returned by this generic function is a function.

To determine the ordered set of applicable methods, the discriminating
function first calls compute-applicable-methods-using-classes. If
compute-applicable-methods-using-classes returns a second value of
false, the discriminating function then calls
compute-applicable-methods.

When compute-applicable-methods-using-classes returns a second value
of true, the discriminating function is permitted to memoize the first
returned value as follows. The discriminating function may reuse the
list of applicable methods without calling
compute-applicable-methods-using-classes again provided that:

(i)   the generic function is being called again with required arguments
      which are instances of the same classes,
(ii)  the generic function has not been reinitialized,
(iii) no method has been added to or removed from the generic function,
(iv)  for all the specializers of all the generic function's methods
      which are classes, their class precedence lists have not changed and
(v)   for any such memoized value, the class precedence list of the
      class of each of the requiredarguments has not changed.

Determination of the effective method is done by calling
compute-effective-method. When the effective method is run, each
method's function is called, and receives as arguments:
(i)  a list of the arguments to the generic function, and
(ii) whatever other arguments are specified in the call-method form
     indicating that the method should be called.
     (See `make-method-lambda' for more information about how method
      functions are called.)

The generic function `compute-discriminating-function' is called, and
its result installed, by `add-method', `remove-method',
`initialize-instance' and `reinitialize-instance'."
  (((generic-function standard-generic-function))
   "No behavior is specified for this method beyond that specified for
the generic function.

This method can be overridden."))

(def-generic-doc compute-effective-method
  "Determine the effective method from a sorted list of method metaobjects.

Parameters:
+ GENERIC-FUNCTION:   a generic function metaobject.
+ METHOD-COMBINATION: a method combination metaobject.
+ METHODS:            a list of method metaobjects.

Return Values:
This generic function returns two values.
+ The first is an effective method,
+ the second is a list of effective method options.

An effective method is a form that describes how the applicable
methods are to be combined. Inside of effective method forms are
call-method forms which indicate that a particular method is to be
called. The arguments to the call-method form indicate exactly how the
method function of the method should be called. (See
make-method-lambda for more details about method functions.)

An effective method option has the same interpretation and syntax as
either the :arguments or the :generic-function option in the long form
of define-method-combination.

More information about the form and interpretation of effective
methods and effective method options can be found under the
description of the define-method-combination macro in the CLOS
specification.

This generic function can be called by the user or the
implementation. It is called by discriminating functions whenever a
sorted list of applicable methods must be converted to an effective
method."
  (((generic-function standard-generic-function) method-combination methods)
   "This method computes the effective method according to the rules
of the method combination type implemented by method-combination.

This method can be overridden."))

(def-generic-doc compute-effective-slot-definition
  "This generic function determines the effective slot definition for a
slot in a class. It is called by compute-slots once for each slot
accessible in instances of class.

Parameters:
+ CLASS a class metaobject.
+ NAME a slot name.
+ DIRECT-SLOT-DEFINITIONS an ordered list of direct slot definition
  metaobjects. The most specific direct slot definition metaobject
  appears first in the list.

Return Values:
The value returned by this generic function is an effective slot
definition metaobject.

This generic function uses the supplied list of direct slot definition
metaobjects to compute the inheritance of slot properties for a single
slot. The returned effective slot definition represents the result of
computing the inheritance. The name of the new effective slot
definition is the same as the name of the direct slot definitions
supplied.

The class of the effective slot definition metaobject is determined by
calling effective-slot-definition-class. The effective slot definition
is then created by calling make-instance."
  (((class standard-class) name direct-slot-definitions)
   "This method implements the inheritance and defaulting of slot
options following the rules described in the \"Inheritance of Slots
and Options\" section of the CLOS Specification.

This method can be extended, but the value returned by the extending
method must be the value returned by this method.")
  (((class funcallable-standard-class) name direct-slot-definitions)
   "This method implements the inheritance and defaulting of slot
options following the rules described in the \"Inheritance of Slots
and Options\" section of the CLOS Specification.

This method can be extended, but the value returned by the extending
method must be the value returned by this method."))

(def-generic-doc compute-slots
  "This generic function computes a set of effective slot definition
metaobjects for the class class. The result is a list of effective
slot definition metaobjects: one for each slot that will be accessible
in instances of class.

Parameters:
+ CLASS a class metaobject.

Return Values:
The value returned is a set of effective slot definition metaobjects.

This generic function proceeds in 3 steps:
1. Collects the full set of direct slot definitions from the
   superclasses of class.
2. Collects direct slot definitions into individual lists per slot
   name, sorted by class precedence list order. For each slot name,
   compute-effective-slot-definition is called.
3. The location for each effective slot definition is set by around-methods.

The list returned by this generic function will not be mutated by the
implementation. The results are undefined if a portable program
mutates the list."
  (((class standard-class))
   "This method implements the specified behavior of the generic
function. This method can be overridden.")
  (((class funcallable-standard-class))
   "This method implements the specified behavior of the generic
function. This method can be overridden.")
  ((:around (class standard-class))
   "This method implements the specified behavior of computing and
storing slot locations. This method cannot be overridden.")
  ((:around (class funcallable-standard-class))
   "This method implements the specified behavior of computing and
storing slot locations. This method cannot be overridden."))

(def-generic-doc direct-slot-definition-class
  "When a class is initialized, each of the canonicalized slot
specifications must be converted to a direct slot definition
metaobject. This generic function is called to determine the class of
that direct slot definition metaobject.

Parameters:
+ CLASS a class metaobject.
+ INITARGS a set of initialization arguments and values (the
  canonicalized slot specification).

Return Values:
The value returned is a subclass of the class direct-slot-definition."
  (((class standard-class) &rest initargs)
   "This method returns the class standard-direct-slot-definition. This
method can be overridden.")
  (((class funcallable-standard-class) &rest initargs)
   "This method returns the class standard-direct-slot-definition. This
method can be overridden."))

(def-generic-doc effective-slot-definition-class
  "This generic function is called by compute-effective-slot-definition
to determine the class of the resulting effective slot definition
metaobject.

Parameters:
+ CLASS a class metaobject.
+ INITARGS the set of initialization arguments and values that will be
  passed to make-instance.

Return Values:
The value returned is a subclass of the class effective-slot-definition."
  (((class standard-class) &rest initargs)
   "This method returns the class standard-effective-slot-definition.
This method can be overridden.")
  (((class funcallable-standard-class) &rest initargs)
   "This method returns the class standard-effective-slot-definition.
This method can be overridden."))

(def-doc ensure-class
  "Define or redefine a class with the specified name, and can be
called by the user or the implementation. It is the functional
equivalent of defclass, and is called by the expansion of the defclass
macro.

Parameters:
+ NAME: a symbol
Some of the keyword arguments accepted by this function are actually
processed by ensure-class-using-class, others are processed during
initialization of the class metaobject (as described in the section
called ``Initialization of Class Metaobjects'').

Return Values:
The result is a class metaobject.

The behavior of this function is actually implemented by the generic
function ensure-class-using-class. When ensure-class is called, it
immediately calls ensure-class-using-class and returns that result as
its own.

The first argument to ensure-class-using-class is computed as follows:

* If name names a class (find-class returns a class when called with
  name) use that class.

* Otherwise use nil.

The second argument is name. The remaining arguments are the complete
set of keyword arguments received by the ensure-class function.
")

(def-generic-doc ensure-class-using-class
  "This generic function is called to define or modify the definition
of a named class. It is called by the ensure-class function. It can
also be called directly.

Parameters:
+ CLASS a class metaobject or nil.
+ NAME a class name.
+ :METACLASS a class metaobject class or a class metaobject class
  name. Defaults to standard-class.
+ :DIRECT-SUPERCLASSES a list of class metaobjects or class names.

Return Values:
The result is a class metaobject.

The generic function computes initialization arguments from the
received keyword arguments:
* The :metaclass argument is excluded.
* The :direct-superclasses argument is converted into a list of class
  metaobjects (existing classes, named classes, or new
  forward-referenced-class instances).
* All other keyword arguments are included directly.

If CLASS is nil, a new class is created via make-instance. If CLASS is
a forward-referenced-class, change-class is called to change its class
to the specified metaclass, followed by reinitialization. If the class
of CLASS does not match the specified metaclass, an error is signaled.
Otherwise, the class is redefined via reinitialize-instance."
  (((class class) name &key metaclass direct-superclasses &allow-other-keys)
   "This method implements the behavior of the generic function in the
case where the class argument is a class. This method can be
overridden.")
  (((class forward-referenced-class) name &key metaclass direct-superclasses &allow-other-keys)
   "This method implements the behavior of the generic function in the
case where the class argument is a forward referenced class.")
  (((class null) name &key metaclass direct-superclasses &allow-other-keys)
   "This method implements the behavior of the generic function in the
case where the class argument is nil."))

(def-doc ensure-generic-function
  "Define a globally named generic function or to specify or modify
options and declarations that pertain to a globally named generic
function as a whole. It can be called by the user or the
implementation.

Parameters:
+ FUNCTION-NAME a symbol or a list of the form (setf symbol).
Some of the keyword arguments accepted by this function are actually
processed by ensure-generic-function-using-class, others are processed
during initialization of the generic function metaobject (as described
in the section called ``Initialization of (def-generic-doc
Metaobjects'').

Return Values:
The result is a generic function metaobject.

It is the functional equivalent of defgeneric, and is called by the
expansion of the defgeneric and defmethod macros.

The behavior of this function is actually implemented by the generic
function ensure-generic-function-using-class. When
ensure-generic-function is called, it immediately calls
ensure-generic-function-using-class and returns that result as its
own.

The first argument to ensure-generic-function-using-class is computed
as follows:

* If function-name names a non-generic function, a macro, or a special
  form, an error is signaled.

* If function-name names a generic function, that generic function
  metaobject is used.

* Otherwise, nil is used.

The second argument is function-name. The remaining arguments are the
complete set of keyword arguments received by ensure-generic-function.
")

(def-generic-doc ensure-generic-function-using-class
  "This generic function is called to define or modify the definition
of a globally named generic function. It is called by the
ensure-generic-function function. It can also be called directly.

Parameters:
+ GENERIC-FUNCTION a generic function metaobject or nil.
+ FUNCTION-NAME a symbol or a list of the form (setf symbol).
+ :GENERIC-FUNCTION-CLASS a class metaobject or a class name.
  Defaults to standard-generic-function.

Return Values:
The result is a generic function metaobject.

The generic function computes initialization arguments from the
received keyword arguments:
* The :generic-function-class argument is excluded.
* The :method-class argument, if supplied, is converted into a class
  metaobject using find-class.
* All other keyword arguments are included directly.

If GENERIC-FUNCTION is nil, a new generic function is created via
make-instance using the specified class and initialization arguments.
The function name is then associated with the new metaobject.

If the class of GENERIC-FUNCTION does not match the specified
generic-function-class, an error is signaled. Otherwise, the generic
function is redefined via reinitialize-instance."
  (((generic-function generic-function) function-name &key generic-function-class &allow-other-keys)
   "This method implements the behavior of the generic function in the
case where function-name names an existing generic function. This
method can be overridden.")
  (((generic-function null) function-name &key generic-function-class &allow-other-keys)
   "This method implements the behavior of the generic function in the
case where function-name names no function, generic function, macro or
special form."))

(def-doc eql-specializer
  "Returns the object associated with eql-specializer during
initialization. The value is guaranteed to be eql to the value
originally passed to intern-eql-specializer, but it is not necessarily
eq to that value.

Parameters:
+ EQL-SPECIALIZER: an eql specializer metaobject

Return Values:
The value returned by this function is an object.


This function signals an error if eql-specializer is not an eql specializer.
")

(def-doc extract-lambda-list
  "Takes a specialized lambda list and returns the lambda list with
the specializers removed. This is a non-destructive operation. Whether
the result shares any structure with the argument is unspecified.

Parameters:
+ SPECIALIZED-LAMBDA-LIST: a specialized lambda list as accepted by def-method.

Return Values:
The result is an unspecialized lambda list.

If the specialized-lambda-list argument does not have legal syntax, an
error is signaled. This syntax checking does not check the syntax of
the actual specializer names, only the syntax of the lambda list and
where the specializers appear.

Examples:

(extract-lambda-list '((p position)))             == (P)

(extract-lambda-list '((p position) x y))         == (P X Y)

(extract-lambda-list '(a (b (eql x)) c &rest i))  == (A B C &OPTIONAL I)

")

(def-doc extract-specializer-names
"Takes a specialized lambda list and returns its specializer
names. This is a non-destructive operation.  Whether the result shares
structure with the argument is unspecified. The results are undefined
if the result of this function is modified.

Parameters:
+ SPECIALIZED-LAMBDA-LIST: a specialized lambda list as accepted by def-method.

Return Values:
The result is a list of specializer names.

The result of this function will be a list with a number of elements
equal to the number of required arguments in
specialized-lambda-list. Specializers are defaulted to the symbol t.

If the specialized-lambda-list argument does not have legal syntax, an
error is signaled. This syntax checking does not check the syntax of
the actual specializer names, only the syntax of the lambda list and
where the specializers appear.

Examples:

(extract-specializer-names '((p position)))            ==> (POSITION)

(extract-specializer-names '((p position) x y))        ==> (POSITION T T)

(extract-specializer-names '(a (b (eql x)) c &rest i)) ==> (T (EQL X) T)

")

(def-generic-doc finalize-inheritance
  "This generic function is called to finalize a class metaobject. This
is described in the section \"Class Finalization Protocol.\"

Parameters:
+ CLASS a class metaobject.

Return Values:
The value returned by this generic function is unspecified.

After finalize-inheritance returns, the class metaobject is finalized
and the result of calling class-finalized-p on the class metaobject
will be true."
  (((class standard-class))
   "No behavior is specified for this method beyond that which is
specified for the generic function.")
  (((class funcallable-standard-class))
   "No behavior is specified for this method beyond that which is
specified for the generic function.")
  (((class forward-referenced-class))
   "This method signals an error."))

(def-generic-doc find-method-combination
  "This generic function is called to determine the method combination
object used by a generic function.

Parameters:
+ GENERIC-FUNCTION a generic function metaobject.
+ METHOD-COMBINATION-TYPE-NAME a symbol which names a type of method
  combination.
+ METHOD-COMBINATION-OPTIONS a list of arguments to the method
  combination type.

Return Values:
The value returned by this generic function is a method combination
metaobject.

Notes:
Further details of method combination metaobjects are not specified.")

(def-doc funcallable-standard-instance-access
  "Provide direct access to a slot in an instance. By usurping the
normal slot lookup protocol, this function is intended to provide
highly optimized access to the slots associated with an instance.

Parameters:
+ INSTANCE: an object.
+ LOCATION: a slot location.

Return Values:
The result of this function is an object.

The following restrictions apply to the use of this function:

* The instance argument must be a funcallable instance (it must have
 been returned by allocate-instance (funcallable-standard-class)).

* The instance argument cannot be an non-updated obsolete instance.

* The location argument must be a location of one of the directly
  accessible slots of the instance's class.

* The slot must be bound.

The results are undefined if any of these restrictions are not met.
")

(def-doc intern-eql-specializer
  "Returns the unique eql specializer metaobject for object, creating
one if necessary. Two calls to intern-eql-specializer with eql
arguments will return the same (i.e., eq) value.

Parameters:
+ OBJECT: any Lisp object.

Return Values:
The result is the eql specializer metaobject for object.

Notes:

The result of calling eql-specializer-object on the result of a call
to intern-eql-special-izer is only guaranteed to be eql to the
original object argument, not necessarily eq.
")

(def-generic-doc make-instance
  "The generic function make-instance creates and returns a new
instance of the given class. Its behavior and use is described in the
CLOS specification.

Parameters:
+ CLASS a class metaobject or a class name.
+ INITARGS a list of alternating initialization argument names and
  values.

Return Values:
The result is a newly allocated and initialized instance of class."
  (((class symbol) &rest initargs)
   "This method simply invokes make-instance recursively on the
arguments (find-class class) and initargs.")
  (((class standard-class) &rest initargs)
   "This method implements the behavior of make-instance described in
the CLOS specification section named \"Object Creation and
Initialization.\"")
  (((class funcallable-standard-class) &rest initargs)
   "This method implements the behavior of make-instance described in
the CLOS specification section named \"Object Creation and
Initialization.\""))

(def-generic-doc make-method-lambda
  "This generic function is called to produce a lambda expression
which can itself be used to produce a method function.

Parameters:
+ GENERIC-FUNCTION a generic function metaobject.
+ METHOD a (possibly uninitialized) method metaobject.
+ LAMBDA-EXPRESSION a lambda expression.
+ ENVIRONMENT the macro expansion environment.

Return Values:
1. A lambda expression.
2. A list of initialization arguments and values.

The first return value must be converted to a method function using
compile, function, or coerce. When called, the method function
receives a list of generic function arguments and a list of next
methods.

For a given generic function and method class, the results of
make-method-lambda and compute-effective-method must be consistent
regarding the number of arguments accepted by the method lambda and
passed by call-method."
  (((generic-function standard-generic-function) (method standard-method) lambda-expression environment)
   "This method returns a method lambda which accepts two arguments:
the list of arguments to the generic function, and the list of next
methods. This method can be overridden."))

(def-generic-doc map-dependents
  "This generic function applies function to each of the dependents of
metaobject.

Parameters:
+ METAOBJECT a class or generic function metaobject.
+ FUNCTION a function which accepts one argument.

Return Values:
The value returned is unspecified.

The function is applied to each dependent once and only once in an
unspecified order.

Notes:
See the \"Dependent Maintenance Protocol\" section for remarks about
the use of this facility."
  (((metaobject standard-class) function)
   "This method cannot be overridden unless add-dependent and
remove-dependent are also overridden for standard-class.")
  (((metaobject funcallable-standard-class) function)
   "This method cannot be overridden unless add-dependent and
remove-dependent are also overridden for funcallable-standard-class.")
  (((metaobject standard-generic-function) function)
   "This method cannot be overridden unless add-dependent and
remove-dependent are also overridden for
standard-generic-function."))

(def-generic-doc reader-method-class
  "This generic function is called to determine the class of reader
methods created during class initialization and reinitialization. The
result must be a subclass of standard-reader-method.

Parameters:
+ CLASS a class metaobject.
+ DIRECT-SLOT a direct slot definition metaobject.
+ INITARGS alternating initialization argument names and values.

Return Values:
The value returned is a class metaobject.

The initargs argument must be the same as will be passed to
make-instance to create the reader method, and must include
:slot-definition."
  (((class standard-class) (direct-slot standard-direct-slot-definition) &rest initargs)
   "This method returns the class standard-reader-method. This method
can be overridden.")
  (((class funcallable-standard-class) (direct-slot standard-direct-slot-definition) &rest initargs)
   "This method returns the class standard-reader-method. This method
can be overridden."))

(def-generic-doc remove-dependent
  "This generic function removes dependent from the dependents of
metaobject. If dependent is not one of the dependents of metaobject,
no error is signaled.

Parameters:
+ METAOBJECT a class or generic function metaobject.
+ DEPENDENT an object.

Return Values:
The value returned by this generic function is unspecified.

The effect of calling add-dependent or remove-dependent while a call
to map-dependents on the same metaobject is in progress is
unspecified.

Notes:
See the \"Dependent Maintenance Protocol\" section for remarks about
the use of this facility."
  (((class standard-class) dependent)
   "This method cannot be overridden unless add-dependent and
map-dependents are also overridden for standard-class.")
  (((class funcallable-standard-class) dependent)
   "This method cannot be overridden unless add-dependent and
map-dependents are also overridden for funcallable-standard-class.")
  (((generic-function standard-generic-function) dependent)
   "This method cannot be overridden unless add-dependent and
map-dependents are also overridden for
standard-generic-function."))

(def-generic-doc remove-direct-method
  "This generic function is called to maintain a set of backpointers
from a specializer to the set of methods specialized to it.

Parameters:
+ SPECIALIZER a specializer metaobject.
+ METHOD a method metaobject.

Return Values:
The value returned by remove-direct-method is unspecified.

This generic function is called by remove-method whenever a method is
removed from a generic function. It is called once for each of the
specializers of the method.

The results are undefined if the specializer argument is not one of
the specializers of the method argument."
  (((specializer class) (method method))
   "This method implements the behavior for class specializers. It
cannot be overridden unless add-direct-method,
specializer-direct-generic-functions, and specializer-direct-methods
are also overridden for class.")
  (((specializer eql-specializer) (method method))
   "This method implements the behavior of the generic function for
eql specializers."))

(def-generic-doc remove-direct-subclass
  "This generic function is called to maintain a set of backpointers
from a class to its direct subclasses. It removes subclass from the
set of direct subclasses of superclass.

Parameters:
+ SUPERCLASS a class metaobject.
+ SUBCLASS a class metaobject.

Return Values:
The value returned by this generic function is unspecified.

Whenever a class is reinitialized, this generic function is called
once with each deleted direct superclass of the class."
  (((superclass class) (subclass class))
   "This method cannot be overridden unless add-direct-subclass and
class-direct-subclasses are also overridden for class."))

(def-generic-doc remove-method
  "This generic function breaks the association between a generic
function and one of its methods.

Parameters:
+ GENERIC-FUNCTION a generic function metaobject.
+ METHOD a method metaobject.

Return Values:
The generic-function argument is returned.

Breaking the association proceeds in four steps:
1. Remove method from generic-function-methods and nullify
   method-generic-function.
2. Call remove-direct-method for each of the method's specializers.
3. Call compute-discriminating-function and install the result.
4. Update the dependents of the generic function."
  (((generic-function standard-generic-function) (method standard-method))
   "No behavior is specified for this method beyond that which is
specified for the generic function."))

(def-doc set-funcallable-instance-function
  "Set or to change the function of a funcallable instance. After
set-funcallable-instance-function is called, any subsequent calls to
funcallable-instance will run the new function.

Parameters:
+ FUNCALLABLE-INSTANCE a funcallable instance
  it must have been returned by allocate-instance (funcallable-standard-class).
+ FUNCTION: a function

Return Values:
The value returned by this function is unspecified.
")

(def-doc (setf class-name)
  "Changes the name of class to new-name. This value is
usually a symbol, or nil if the class has no name.

Parameters:
+ CLASS    a class metaobject.
+ NEW-NAME any Lisp object.

Return Values:
This function returns its new-name argument.

This function works by calling reinitialize-instance with class as its
first argument, the symbol :name as its second argument and new-name
as its third argument.
")

(def-doc (setf generic-function-name)
  "Changes the name of generic-function to new-name. This value is
usually a function name (i.e., a symbol or a list of the form (setf
symbol)) or nil, if the generic function is to have no name.

Parameters:
+ GENERIC-FUNCTION: a generic function metaobject.
+ NEW-NAME:         a function name or nil.

Return Values:
This function returns its new-name argument.

This function works by calling reinitialize-instance with
generic-function as its first argument, the symbol :name as its second
argument and new-name as its third argument.
")

(def-generic-doc (setf slot-value-using-class)
  "This generic function implements the behavior of the (setf
slot-value) function. It is called by (setf slot-value) with the class
of object as its second argument and the pertinent effective slot
definition metaobject as its fourth argument.

Parameters:
+ NEW-VALUE an object.
+ CLASS a class metaobject. It is the class of the object argument.
+ OBJECT an object.
+ SLOT an effective slot definition metaobject.

Return Values:
This generic function returns the new-value argument.

The generic function (setf slot-value-using-class) sets the value
contained in the given slot of the given object to the given new
value; any previous value is lost.

The results are undefined if the class argument is not the class of
the object argument, or if the slot argument does not appear among the
set of effective slots associated with the class argument."
  ((new-value (class standard-class) object (slot standard-effective-slot-definition))
   "These methods implement the full behavior of this generic function
for slots with allocation :instance and :class. If the supplied slot
has an allocation other than :instance or :class an error is signaled.

Overriding these methods is permitted, but may require overriding
other methods in the standard implementation of the slot access
protocol.")
  ((new-value (class funcallable-standard-class) object (slot standard-effective-slot-definition))
   "These methods implement the full behavior of this generic function
for slots with allocation :instance and :class. If the supplied slot
has an allocation other than :instance or :class an error is signaled.

Overriding these methods is permitted, but may require overriding
other methods in the standard implementation of the slot access
protocol.")
  ((new-value (class built-in-class) object slot)
   "This method signals an error."))

(def-generic-doc slot-boundp-using-class
  "This generic function implements the behavior of the slot-boundp
function. It is called by slot-boundp with the class of object as its
first argument and the pertinent effective slot definition metaobject
as its third argument.

Parameters:
+ CLASS a class metaobject. It is the class of the object argument.
+ OBJECT an object.
+ SLOT an effective slot definition metaobject.

Return Values:
This generic function returns true or false.

The generic function slot-boundp-using-class tests whether a specific
slot in an instance is bound.

The results are undefined if the class argument is not the class of
the object argument, or if the slot argument does not appear among the
set of effective slots associated with the class argument.

Notes:
In cases where the class metaobject class does not distinguish unbound
slots, true should be returned."
  (((class standard-class) object (slot standard-effective-slot-definition))
   "These methods implement the full behavior of this generic function
for slots with allocation :instance and :class. If the supplied slot
has an allocation other than :instance or :class an error is signaled.

Overriding these methods is permitted, but may require overriding
other methods in the standard implementation of the slot access
protocol.")
  (((class funcallable-standard-class) object (slot standard-effective-slot-definition))
   "These methods implement the full behavior of this generic function
for slots with allocation :instance and :class. If the supplied slot
has an allocation other than :instance or :class an error is signaled.

Overriding these methods is permitted, but may require overriding
other methods in the standard implementation of the slot access
protocol.")
  (((class built-in-class) object slot)
   "This method signals an error."))

(def-generic-doc slot-makunbound-using-class
  "This generic function implements the behavior of the slot-makunbound
function. It is called by slot-makunbound with the class of object as
its first argument and the pertinent effective slot definition
metaobject as its third argument.

Parameters:
+ CLASS a class metaobject. It is the class of the object argument.
+ OBJECT an object.
+ SLOT an effective slot definition metaobject.

Return Values:
This generic function returns its object argument.

The generic function slot-makunbound-using-class restores a slot in an
object to its unbound state. The interpretation of \"restoring a slot
to its unbound state\" depends on the class metaobject class.

The results are undefined if the class argument is not the class of
the object argument, or if the slot argument does not appear among the
set of effective slots associated with the class argument."
  (((class standard-class) object (slot standard-effective-slot-definition))
   "These methods implement the full behavior of this generic function
for slots with allocation :instance and :class. If the supplied slot
has an allocation other than :instance or :class an error is signaled.

Overriding these methods is permitted, but may require overriding
other methods in the standard implementation of the slot access
protocol.")
  (((class funcallable-standard-class) object (slot standard-effective-slot-definition))
   "These methods implement the full behavior of this generic function
for slots with allocation :instance and :class. If the supplied slot
has an allocation other than :instance or :class an error is signaled.

Overriding these methods is permitted, but may require overriding
other methods in the standard implementation of the slot access
protocol.")
  (((class built-in-class) object slot)
   "This method signals an error."))

(def-generic-doc slot-value-using-class
  "This generic function implements the behavior of the slot-value
function. It is called by slot-value with the class of object as its
first argument and the pertinent effective slot definition metaobject
as its third argument.

Parameters:
+ CLASS a class metaobject. It is the class of the object argument.
+ OBJECT an object.
+ SLOT an effective slot definition metaobject.

Return Values:
The value returned by this generic function is an object.

The generic function slot-value-using-class returns the value
contained in the given slot of the given object. If the slot is
unbound slot-unbound is called.

The results are undefined if the class argument is not the class of
the object argument, or if the slot argument does not appear among the
set of effective slots associated with the class argument."
  (((class standard-class) object (slot standard-effective-slot-definition))
   "These methods implement the full behavior of this generic function
for slots with allocation :instance and :class. If the supplied slot
has an allocation other than :instance or :class an error is signaled.

Overriding these methods is permitted, but may require overriding
other methods in the standard implementation of the slot access
protocol.")
  (((class funcallable-standard-class) object (slot standard-effective-slot-definition))
   "These methods implement the full behavior of this generic function
for slots with allocation :instance and :class. If the supplied slot
has an allocation other than :instance or :class an error is signaled.

Overriding these methods is permitted, but may require overriding
other methods in the standard implementation of the slot access
protocol.")
  (((class built-in-class) object slot)
   "This method signals an error."))

(def-generic-doc specializer-direct-generic-functions
  "Returns the possibly empty set of those generic functions which
have a method with specializer as a specializer. The elements of this
set are generic function metaobjects. This value is maintained by the
generic functions add-direct-method and remove-direct-method.

Parameters:
+ SPECIALIZER a specializer metaobject.

Return Values:
The result of this generic function is a possibly empty list of
generic function metaobjects.
"
  (((specializer class))
   "No behavior is specified for this method beyond that which is
specified for the generic function.

This method cannot be overridden unless the following methods are
overridden as well:

 add-direct-method (class method)
 remove-direct-method (class method)
 specializer-direct-methods (class)
")
  (((specializer eql-specializer))
"No behavior is specified for this method beyond that which is
specified for the generic function."))

(def-generic-doc specializer-direct-methods
  "Returns the possibly empty set of those methods, connected to generic
functions, which have specializer as a specializer. The elements of
this set are method metaobjects. This value is maintained by the
generic functions add-direct-method and remove-direct-method.

Parameters:
+ SPECIALIZER: a specializer metaobject.

Return Values:
The result of this generic function is a possibly empty list of method metaobjects."
  (((specializer class))
   "No behavior is specified for this method beyond that which is
specified for the generic function.

This method cannot be overridden unless the following methods are
overridden as well:

 add-direct-method (class method)
 remove-direct-method (class method)
 specializer-direct-generic-functions (class)
")
  (((specializer (eql 'specializer)))
   "No behavior is specified for this method beyond that which is
specified for the generic function."))

(def-doc standard-instance-access
  "Provide direct access to a slot in an instance. By usurping the
normal slot lookup protocol, this function is intended to provide
highly optimized access to the slots associated with an instance.

Parameters:
+ INSTANCE: an object
+ LOCATION: a slot location

Return Values:
The result of this function is an object.

The following restrictions apply to the use of this function:

* The instance argument must be a standard instance (it must have been
  returned by allocate-instance (standard-class)).

* The instance argument cannot be an non-updated obsolete instance.

* The location argument must be a location of one of the directly
  accessible slots of the instance's class.

* The slot must be bound.

The results are undefined if any of these restrictions are not met.
")

(def-generic-doc update-dependent
  "Update a dependent of metaobject.

Parameters:
+ METAOBJECT: a class or generic function metaobject.
  It is the metaobject being reinitialized or otherwise
  modified.
+ DEPENDENT:  an object.
  It is the dependent being updated.
+ INITARGS:   a list of the initialization arguments
  for the metaobject redefinition.

Return Values:
The value returned by update-dependent is unspecified.

When a class or a generic function is reinitialized each of its
dependents is updated. The initargs argument to update-dependent is
the set of initialization arguments received by reinitialize-instance.

When a method is added to a generic function, each of the generic
function's dependents is updated. The initargs argument is a list of
two elements: the symbol add-method, and the method that was added.

When a method is removed from a generic function, each of the generic
function's dependents is updated. The initargs argument is a list of
two elements: the symbol remove-method, and the method that was
removed.

In each case, map-dependents is used to call update-dependent on each
of the dependents. So, for example, the update of a generic function's
dependents when a method is added could be performed by the following
code:

  (map-dependents generic-function
                  #'(lambda (dep)
                      (update-dependent generic-function
                                        dep
                                        'add-method
                                        new-method

Methods:

There are no specified methods on this generic function.

Notes:

See the ``Dependent Maintenance Protocol'' section for remarks about
the use of this facility.
")

(def-generic-doc validate-superclass

"Determine whether the class superclass is suitable for use as a superclass of class.

Parameters:
+ CLASS:      a class metaobject.
+ SUPERCLASS: a class metaobject.

Return Values:
This generic function returns true or false.

This generic function can be be called by the implementation or user
code. It is called during class metaobject initialization and
reinitialization, before the direct superclasses are stored. If this
generic function returns false, the initialization or reinitialization
will signal an error."
  (((class class) (superclass class))
   "This method returns true in three situations:

(i)   If the superclass argument is the class named t,
(ii)  if the class of the class argument is the same as
      the class of the superclass argument or
(iii) if the classes one of the arguments is standard-class and
      the class of the other is funcallable-standard-class.

In all other cases, this method returns false.

This method can be overridden.

Notes:

Defining a method on validate-superclass requires detailed knowledge
of of the internal protocol followed by each of the two class
metaobject classes. A method on validate-superclass which returns true
for two different class metaobject classes declares that they are
compatible.
"))

(def-generic-doc writer-method-class
  "Determine the class of writer methods created during class
initialization and reinitialization. The result must be a subclass of
standard-writer-method.

Parameters:
+ CLASS:       a class metaobject.
+ DIRECT-SLOT: a direct slot definition metaobject.
+ INITARGS:    a list of initialization arguments and values.

Return Values:
The value returned is a class metaobject.

The initargs argument must be the same as will be passed to
make-instance to create the reader method. The initargs must include
:slot-definition with slot-definition as its value.

Methods:
(standard-class standard-direct-slot-definition &rest initargs)
(funcallable-standard-class standard-direct-slot-definition &rest initargs)

These methods returns the class standard-writer-method.
These methods can be overridden.")

;;;; mopdoc.lisp ends here
